// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76670 to 76675, queries 76676, 76677 and 76688, page 76678, report 76679, xmlport 76680 and
// codeunits 76681 to 76687, 76689 and 76690
// Probe: which statements on a table send the plain Inserts that are still waiting in BC's insert buffer, and what the send gives (AL Runner
// issue 8993). RowVersionCommitSend.al, RowVersionSendOrder.al and RowVersionReReadShapes.al pin the sends of a Commit(), a read, a Modify and
// the end of a test or an `if Codeunit.Run`, for a Record or RecordRef of the same table. This file adds the other statements and shapes.
// Shape of every cell unless it says otherwise: a committed counter row; three plain Inserts of "RBF Row" with a Modify of the counter after
// each (a number series shape); the statement under test; one more counter Modify (the marker); Commit(); a Get of each row. A send at the
// statement shows as row1-counter = -3 (the rows sit below the marker), no send before the Commit() as +1 and aftercommit-rowlast = 0.
// Observation names: x/y is the relation of x to y; x-y is the difference of two row versions (a count of versions handed out between them).
// Each test runs its body up to four times and passes on the first attempt whose observations all match (corpus issue 1063: another
// session's write only raises a difference).
// Measured on BC 27.5, 28.5 and 29.0 on Linux (a standalone app first, then local runs of the CI leg; the same on all three unless said):
// - Control (no statement): the Commit() sends the rows after the marker (row1-counter +1).
// - Sends the table's waiting Inserts before the marker (row1-counter -3): a Query over the table (Open, Read; also one that reads its
//   SystemRowVersion column, which equals the version of the row a Get shows), the FlowFields Count, Sum and Exist over the table read from
//   a committed row of another table, a Get of the table inside an event subscriber of another table's OnAfterInsert, inside an OnValidate
//   trigger of another table and inside a plain Codeunit.Run, a TestPage over the table
//   (OpenView then First and Next, and GoToRecord), a report with a dataitem on it (Report.SaveAs Xml), an XMLport export of it, Validate of a
//   field whose TableRelation points at it, SetLoadFields followed by FindFirst or by Get, Find('=') or Find('-') followed by Next,
//   ModifyAll and DeleteAll with a filter that matches no row.
// - Sends nothing: a Query over another table (its Insert waits and is sent by the Commit() after the marker), LockTable() of the table.
// - A read of a waiting Insert buffer's SystemRowVersion sends the table's rows only (two rows of "RBF Row" with one of "RBF Other" between
//   them: the other table's row is sent by the Commit(), after the marker). The buffer shows the last version of the batch.
// - A copy of a waiting Insert buffer (Copy := I1, Copy.Copy(I1)) read before any send sends the rows and shows the last version of the batch,
//   as every Insert buffer does after the send; a copy read after the Commit() shows the same value. The stored row 1 keeps its own version.
// - After a Commit() sent three rows, a Modify through the first Insert buffer (it shows the last version) raises no error and gives row 1 a
//   version above row 3.
// - Rolled back Inserts (asserterror, or a failed `if Codeunit.Run`): rows still waiting hand out no version (the next Insert gets
//   LastUsedRowVersion() + 1); rows that a read of the table had sent before the rollback keep their three versions used (the next Insert gets + 4).
// - ChangeCompany ("RBF Row" Inserts in this company A and the other company B): an Insert into the table in B sends the waiting rows of A first
//   (A1 B2 gives A1 = marker - 2, B2 = marker + 1), and an Insert into A sends B's waiting rows first (B2 A1 gives B2 = marker - 2, A1 = marker + 1);
//   A1 B2 A3 sends A1 at B2's Insert, B2 at A3's Insert and A3 at the Commit(). A Get of the table in A while B has a waiting row sends B's
//   row too (A1 B2 then Get gives both below the marker). A waiting row of another table and the rows left at the Commit() (A1 B2 U1 A3 gives
//   A1 and B2 below the marker, U1 and A3 after it, in insert order, U1 first) are sent in insert order by the Commit().
// - Three tables with waiting rows at one Commit(): sent table by table in the order of each table's first Insert, in insert order inside a
//   table, with consecutive versions (U1 V1 T1 T2 V2 U2 gives U1 U2 V1 V2 T1 T2).
// - Number of waiting Inserts of one table ("RBF Row", Ids 1 to N, with or without a counter Modify after each): up to four rows wait and the
//   Commit() sends them after the marker; the fifth waiting Insert sends all five at once, consecutive, at that Insert (LastUsedRowVersion()
//   rises by five there); rows six and seven wait again and the Commit() sends them after the marker; the tenth Insert sends rows six to ten
//   at that Insert, the eleventh row is sent by the Commit() after the marker. Versions handed out in between (counter Modifies) come before
//   the batch: rows 1 to 5 are 5 to 9 after four counter Modifies.
// - Gap: versions handed out by other tables between the first waiting Insert and the send (three counter Modifies after row 1, one after row 2,
//   for one cell also a Modify of the "RBF Holder" row): an Insert takes no version itself; the send, by a Get or by the Commit(), gives the
//   rows consecutive versions above every version handed out before it.
// - A duplicate Insert (Id 1 exists and is committed) raises DB:RecordExists ("The record in table RBF Row already exists. Identification
//   fields and values: Id='1'") not at the Insert but at the next statement that sends: an Insert or a read in the other company, an Insert of
//   a row of another table in the other company, a Get of the table in this company; an Insert of a row of another table in this company
//   does not raise, the Commit() does. Afterwards the committed row is the only row of this company and the other company has none.
// - Rename of a parent row that waiting rows of "RBF Row" have a TableRelation to: the parent gets its version first, then the waiting rows are
//   sent and rewritten by the cascade (parent = marker - 7, rows = marker - 3 .. - 1, Parent Id of the rows = the new key).
// - A plain Insert and a Modify of a temporary record between waiting Inserts hand out no version.
// - FlowFields Max, Min and Sum over SystemRowVersion of a table after the send: Sum raises DB:SumOnNoneNumeric on all three versions. Max and
//   Min equal the rows on 27.5 and 28.5; on 29.0 they raise NDBCS:IncompatibleSqlType.
// - BC 29.1 is not measured: the `#if BC29PLUS` branch (Max and Min raise) was read on 29.0 only, and the corpus CI leg for 29.1 is its
//   first reading. If 29.1 differs, the guard needs a finer split.
// - Report on BC 29: the report cell asserts relations only (rows read, row1 below the counter, rows ascending, the Commit() row after the
//   rows). The exact differences are not measured, because the BC 29 report engine takes a version of its own during Report.SaveAs. A runner
//   must not claim consecutive versions for rows a report reads.
// Not measured (a runner must refuse these, not serve them on this file's authority): a statement kind not listed above (a RecordRef or Record
// statement not named, CalcSums, FlowFilters, a report with an RDLC layout, TestPage OpenEdit or OpenNew, Page.Run, a page action, a
// subscriber of the table's own events), three or more companies, a checked Insert in another company, a Rename with waiting rows in the
// parent table or in a second table of the cascade, Next after FindFirst or FindLast, a ModifyAll that modifies a row after a waiting Insert,
// a query with a join or an aggregate column, more than eleven waiting rows per table, a duplicate after the fifth waiting row, Blob and
// AutoIncrement tables.
// BC versions: 27+

table 76670 "RBF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Decimal) { }
        field(4; "Parent Id"; Integer) { TableRelation = "RBF Parent".Id; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// A second table. Its OnValidate trigger reads "RBF Row" for Id 901 (cell valget).
table 76671 "RBF Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Row: Record "RBF Row";
            begin
                if Id = 901 then
                    Row.Get(1);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76672 "RBF Third"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The committed row that each Insert modifies (a number series shape).
table 76673 "RBF Counter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Last; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76674 "RBF Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// A committed row whose FlowFields read "RBF Row", and whose Row Id field has a TableRelation to it.
table 76675 "RBF Holder"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Row Id"; Integer) { TableRelation = "RBF Row".Id; }
        field(3; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("RBF Row"); }
        field(4; Total; Decimal) { FieldClass = FlowField; CalcFormula = sum("RBF Row".Amount); }
        field(5; Has; Boolean) { FieldClass = FlowField; CalcFormula = exist("RBF Row"); }
        field(6; MaxRv; BigInteger) { FieldClass = FlowField; CalcFormula = max("RBF Row".SystemRowVersion); }
        field(7; MinRv; BigInteger) { FieldClass = FlowField; CalcFormula = min("RBF Row".SystemRowVersion); }
        field(8; SumRv; BigInteger) { FieldClass = FlowField; CalcFormula = sum("RBF Row".SystemRowVersion); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

query 76676 "RBF Row Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "RBF Row")
        {
            column(Id; Id) { }
            column(Name; Name) { }
        }
    }
}

query 76677 "RBF Row Rv Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "RBF Row")
        {
            column(Id; Id) { }
            column(Rv; SystemRowVersion) { }
        }
    }
}

query 76688 "RBF Other Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Other; "RBF Other")
        {
            column(Id; Id) { }
        }
    }
}

page 76678 "RBF Row List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "RBF Row";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

report 76679 "RBF Row Report"
{
    ProcessingOnly = false;
    DefaultLayout = RDLC;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RBF Row")
        {
            column(IdCol; Id) { }
        }
    }
}

xmlport 76680 "RBF Row Xp"
{
    Direction = Export;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "RBF Row")
            {
                fieldelement(IdEl; Row.Id) { }
            }
        }
    }
}

// local object: the subscriber of cell subget; it reads "RBF Row" when a row with Id 900 is inserted into "RBF Other".
codeunit 76681 "RBF Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"RBF Other", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnOtherInsert(var Rec: Record "RBF Other")
    var
        Row: Record "RBF Row";
    begin
        if Rec.Id = 900 then
            Row.Get(1);
    end;
}

// local object: cell runget reads "RBF Row" inside a plain Codeunit.Run.
codeunit 76682 "RBF Run Get"
{
    trigger OnRun()
    var
        Row: Record "RBF Row";
    begin
        Row.Get(1);
    end;
}

// local object: cell rollbackrun. Inserts rows 1, 2, 3 and raises; Rec.Id = 1 reads the table before it raises.
codeunit 76683 "RBF Run Fail"
{
    TableNo = "RBF Third";

    trigger OnRun()
    var
        Row: Record "RBF Row";
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Row.Init();
            Row.Id := I;
            Row.Insert();
        end;
        if Rec.Id = 1 then
            Row.Get(1);
        Error('rolled back');
    end;
}

// local object: cell commitmodify modifies the record it is given inside a Codeunit.Run.
codeunit 76684 "RBF Run Modify"
{
    TableNo = "RBF Row";

    trigger OnRun()
    begin
        Rec.Name := 'changed';
        Rec.Modify();
    end;
}

// local object: the shared steps of the bulk flush tests. Every cell: Clean(); three plain Inserts of "RBF Row" with a counter Modify
// after each (unless the cell says otherwise); the statement under test; one more counter Modify (the marker); Commit(); a Get of each
// row. A flush at the statement shows as row1-counter = -3 (the rows sit below the marker), no flush as +1.
codeunit 76685 "RBF Steps"
{
    var
        Mark: BigInteger;

    procedure Rel(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    local procedure Diff(Value: BigInteger; Other: BigInteger): Text
    begin
        exit(Format(Value - Other, 0, 9));
    end;

    // Empties every table, inserts the committed counter, parent and holder rows, commits, and keeps Mark := LastUsedRowVersion().
    // Rows of "RBF Row" in the other company are deleted too (when there is one).
    procedure Clean()
    var
        Row: Record "RBF Row";
        Other: Record "RBF Other";
        Third: Record "RBF Third";
        Counter: Record "RBF Counter";
        Parent: Record "RBF Parent";
        Holder: Record "RBF Holder";
        OtherRow: Record "RBF Row";
        OtherName: Text;
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Third.DeleteAll();
        Counter.DeleteAll();
        Parent.DeleteAll();
        Holder.DeleteAll();
        OtherName := OtherCompany();
        if OtherName <> '' then begin
            OtherRow.ChangeCompany(OtherName);
            OtherRow.DeleteAll();
        end;
        Counter.Id := 1;
        Counter.Insert();
        Parent.Id := 1;
        Parent.Insert();
        Holder.Id := 1;
        Holder.Insert();
        Commit();
        Mark := LastUsedRowVersion();
    end;

    procedure OtherCompany(): Text
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
        exit('');
    end;

    local procedure NextCode()
    var
        Counter: Record "RBF Counter";
    begin
        Counter.Get(1);
        Counter.Last += 1;
        Counter.Modify();
    end;

    local procedure CounterVersion(): BigInteger
    var
        Counter: Record "RBF Counter";
    begin
        Counter.Get(1);
        exit(Counter.SystemRowVersion);
    end;

    local procedure InsertRow(var Row: Record "RBF Row"; Id: Integer)
    begin
        Row.Init();
        Row.Id := Id;
        Row.Amount := Id;
        Row.Insert();
        NextCode();
    end;

    local procedure InsertRowOfParent(var Row: Record "RBF Row"; Id: Integer; ParentId: Integer)
    begin
        Row.Init();
        Row.Id := Id;
        Row.Amount := Id;
        Row."Parent Id" := ParentId;
        Row.Insert();
        NextCode();
    end;

    local procedure InsertThree(var I1: Record "RBF Row"; var I2: Record "RBF Row"; var I3: Record "RBF Row")
    begin
        InsertRow(I1, 1);
        InsertRow(I2, 2);
        InsertRow(I3, 3);
    end;

    // The marker, Commit(), a Get of rows 1 .. N. Observes the differences between the rows and to the marker.
    local procedure Tail(var Observer: Codeunit "Probe Observer"; N: Integer; var R: array[3] of BigInteger)
    var
        G: Record "RBF Row";
        AfterCommit: BigInteger;
        CounterRv: BigInteger;
        I: Integer;
    begin
        NextCode();
        Commit();
        AfterCommit := LastUsedRowVersion();
        for I := 1 to N do begin
            G.Get(I);
            R[I] := G.SystemRowVersion;
        end;
        CounterRv := CounterVersion();
        Observer.Observe('row1-counter', Diff(R[1], CounterRv));
        if N >= 2 then
            Observer.Observe('row2-row1', Diff(R[2], R[1]));
        if N >= 3 then
            Observer.Observe('row3-row2', Diff(R[3], R[2]));
        Observer.Observe('aftercommit-rowlast', Diff(AfterCommit, R[N]));
    end;

    // Like Tail, but only the relations: the report engine of BC 29 hands out a version of its own while it runs (corpus: the difference
    // varies between runs).
    local procedure TailRelations(var Observer: Codeunit "Probe Observer"; var R: array[3] of BigInteger)
    var
        G: Record "RBF Row";
        AfterCommit: BigInteger;
        I: Integer;
    begin
        NextCode();
        Commit();
        AfterCommit := LastUsedRowVersion();
        for I := 1 to 3 do begin
            G.Get(I);
            R[I] := G.SystemRowVersion;
        end;
        Observer.Observe('row1/counter', Rel(R[1], CounterVersion()));
        Observer.Observe('row2/row1', Rel(R[2], R[1]));
        Observer.Observe('row3/row2', Rel(R[3], R[2]));
        Observer.Observe('aftercommit/rowlast', Rel(AfterCommit, R[3]));
    end;

    // Cell: the statement named by Cell between the Inserts and the marker.
    procedure Statement(var Observer: Codeunit "Probe Observer"; Cell: Text)
    var
        I1: Record "RBF Row";
        I2: Record "RBF Row";
        I3: Record "RBF Row";
        F: Record "RBF Row";
        Other: Record "RBF Other";
        Holder: Record "RBF Holder";
        Q: Query "RBF Row Query";
        QRv: Query "RBF Row Rv Query";
        QOther: Query "RBF Other Query";
        TempBlob: Codeunit "Temp Blob";
        TestPg: TestPage "RBF Row List";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Xml: Text;
        R: array[3] of BigInteger;
        Count: Integer;
        FirstRv: BigInteger;
        Found: Boolean;
    begin
        Clean();
        InsertThree(I1, I2, I3);
        case Cell of
            'none':
                ;
            'query':
                begin
                    Q.Open();
                    while Q.Read() do
                        Count += 1;
                    Q.Close();
                    Observer.Observe('query/rows', Format(Count));
                end;
            'queryother':
                begin
                    Other.Id := 5;
                    Other.Insert();
                    QOther.Open();
                    while QOther.Read() do
                        Count += 1;
                    QOther.Close();
                    Observer.Observe('query/rows', Format(Count));
                end;
            'queryrv':
                begin
                    QRv.Open();
                    while QRv.Read() do begin
                        Count += 1;
                        if Count = 1 then
                            FirstRv := QRv.Rv;
                    end;
                    QRv.Close();
                    Observer.Observe('query/rows', Format(Count));
                end;
            'ffcount':
                begin
                    Holder.Get(1);
                    Holder.CalcFields(Cnt);
                    Observer.Observe('holder/cnt', Format(Holder.Cnt));
                end;
            'ffsum':
                begin
                    Holder.Get(1);
                    Holder.CalcFields(Total);
                    Observer.Observe('holder/total', Format(Holder.Total, 0, 9));
                end;
            'ffexist':
                begin
                    Holder.Get(1);
                    Holder.CalcFields(Has);
                    Observer.Observe('holder/has', Format(Holder.Has));
                end;
            'subget':
                begin
                    Other.Id := 900;
                    Other.Insert(true);
                end;
            'valget':
                begin
                    Other.Id := 901;
                    Other.Validate(Name, 'x');
                end;
            'runget':
                Codeunit.Run(Codeunit::"RBF Run Get");
            'pageopen':
                begin
                    TestPg.OpenView();
                    Observer.Observe('page/first', Format(TestPg.First()));
                    Observer.Observe('page/id1', TestPg.Id.Value());
                    Observer.Observe('page/next', Format(TestPg.Next()));
                    Observer.Observe('page/id2', TestPg.Id.Value());
                    TestPg.Close();
                end;
            'pagegoto':
                begin
                    TestPg.OpenView();
                    Observer.Observe('page/goto', Format(TestPg.GoToRecord(I2)));
                    Observer.Observe('page/id', TestPg.Id.Value());
                    TestPg.Close();
                end;
            'report':
                begin
                    TempBlob.CreateOutStream(OutS);
                    Report.SaveAs(Report::"RBF Row Report", '', ReportFormat::Xml, OutS);
                    TempBlob.CreateInStream(InS, TextEncoding::UTF8);
                    while not InS.EOS() do begin
                        InS.ReadText(Line);
                        Xml += Line;
                    end;
                    Observer.Observe('report/rows', Format((StrLen(Xml) - StrLen(Xml.Replace('name="IdCol"', ''))) div StrLen('name="IdCol"')));
                end;
            'xmlport':
                begin
                    TempBlob.CreateOutStream(OutS);
                    Xmlport.Export(Xmlport::"RBF Row Xp", OutS);
                    TempBlob.CreateInStream(InS, TextEncoding::UTF16);
                    while not InS.EOS() do begin
                        InS.ReadText(Line);
                        Xml += Line;
                    end;
                    Observer.Observe('xmlport/rows', Format((StrLen(Xml) - StrLen(Xml.Replace('<IdEl>', ''))) div StrLen('<IdEl>')));
                end;
            'relvalidate':
                begin
                    Holder.Get(1);
                    Holder.Validate("Row Id", 1);
                    Observer.Observe('holder/rowid', Format(Holder."Row Id"));
                end;
            'locktable':
                F.LockTable();
            'loadfind':
                begin
                    F.SetLoadFields(Name);
                    Found := F.FindFirst();
                    Observer.Observe('read/found', Format(Found));
                    Observer.Observe('read/id', Format(F.Id));
                end;
            'loadget':
                begin
                    F.SetLoadFields(Name);
                    Found := F.Get(2);
                    Observer.Observe('read/found', Format(Found));
                    Observer.Observe('read/id', Format(F.Id));
                end;
            'findeqnext':
                begin
                    F.Id := 2;
                    Found := F.Find('=');
                    Observer.Observe('find/found', Format(Found));
                    Observer.Observe('find/id', Format(F.Id));
                    Observer.Observe('next/count', Format(F.Next()));
                    Observer.Observe('next/id', Format(F.Id));
                end;
            'findminusnext':
                begin
                    Found := F.Find('-');
                    Observer.Observe('find/found', Format(Found));
                    Observer.Observe('find/id', Format(F.Id));
                    Observer.Observe('next/count', Format(F.Next()));
                    Observer.Observe('next/id', Format(F.Id));
                end;
            'modifyallnone':
                begin
                    F.SetRange(Id, 90, 99);
                    F.ModifyAll(Name, 'x');
                end;
            'deleteallnone':
                begin
                    F.SetRange(Id, 90, 99);
                    F.DeleteAll();
                end;
        end;
        if Cell = 'report' then
            TailRelations(Observer, R)
        else
            Tail(Observer, 3, R);
        if Cell = 'queryrv' then begin
            Observer.Observe('query/rv-row1', Rel(FirstRv, R[1]));
            Observer.Observe('query/rv-row3', Rel(FirstRv, R[3]));
        end;
    end;

    // Cells P6: a copy of a pending Insert buffer, by assignment (Method false) or Copy() (Method true); ReadFirst reads the copy's
    // SystemRowVersion before any send, else the copies are read after the Commit().
    procedure CopyOfBuffer(var Observer: Codeunit "Probe Observer"; Method: Boolean; ReadFirst: Boolean)
    var
        I1: Record "RBF Row";
        I2: Record "RBF Row";
        I3: Record "RBF Row";
        CopyRec: Record "RBF Row";
        Stored: Record "RBF Row";
        CopyRv: BigInteger;
        R: array[3] of BigInteger;
    begin
        Clean();
        InsertThree(I1, I2, I3);
        if Method then
            CopyRec.Copy(I1)
        else
            CopyRec := I1;
        if ReadFirst then
            CopyRv := CopyRec.SystemRowVersion;
        Tail(Observer, 3, R);
        if ReadFirst then begin
            Observer.Observe('copyread/row1', Rel(CopyRv, R[1]));
            Observer.Observe('copyread/row3', Rel(CopyRv, R[3]));
            Observer.Observe('copyread/0', Rel(CopyRv, 0));
        end;
        Observer.Observe('copynow/row1', Rel(CopyRec.SystemRowVersion, R[1]));
        Observer.Observe('copynow/row3', Rel(CopyRec.SystemRowVersion, R[3]));
        Observer.Observe('copynow/buffer1', Rel(CopyRec.SystemRowVersion, I1.SystemRowVersion));
        Observer.Observe('buffer1/row3', Rel(I1.SystemRowVersion, R[3]));
        Stored.Get(1);
        Observer.Observe('stored1/row1', Rel(Stored.SystemRowVersion, R[1]));
    end;

    // Cells P7: a read of a pending Insert buffer's SystemRowVersion. Rows: TwoT = rows 1 and 2 of "RBF Row"; with WithOther a row of
    // "RBF Other" is inserted between them (T1, U1, T2); else three rows of "RBF Row".
    procedure BufferRead(var Observer: Codeunit "Probe Observer"; Rows: Integer; WithOther: Boolean)
    var
        I1: Record "RBF Row";
        I2: Record "RBF Row";
        I3: Record "RBF Row";
        U: Record "RBF Other";
        G: Record "RBF Other";
        BufferRv: BigInteger;
        R: array[3] of BigInteger;
    begin
        Clean();
        InsertRow(I1, 1);
        if WithOther then begin
            U.Id := 1;
            U.Insert();
            NextCode();
        end;
        InsertRow(I2, 2);
        if Rows = 3 then
            InsertRow(I3, 3);
        BufferRv := I1.SystemRowVersion;
        Tail(Observer, Rows, R);
        Observer.Observe('buffer/row1', Rel(BufferRv, R[1]));
        Observer.Observe('buffer/rowlast', Rel(BufferRv, R[Rows]));
        Observer.Observe('buffer/0', Rel(BufferRv, 0));
        if WithOther then begin
            G.Get(1);
            Observer.Observe('other/counter', Diff(G.SystemRowVersion, CounterVersion()));
            Observer.Observe('other/rowlast', Rel(G.SystemRowVersion, R[Rows]));
        end;
    end;

    // Cell P8: after the Commit() sent three rows, a Modify through the first Insert buffer (it shows the last version).
    procedure CommitThenModify(var Observer: Codeunit "Probe Observer")
    var
        I1: Record "RBF Row";
        I2: Record "RBF Row";
        I3: Record "RBF Row";
        G: Record "RBF Row";
        Ok: Boolean;
        R: array[3] of BigInteger;
    begin
        Clean();
        InsertThree(I1, I2, I3);
        Tail(Observer, 3, R);
        Observer.Observe('buffer1/row3', Rel(I1.SystemRowVersion, R[3]));
        Ok := Codeunit.Run(Codeunit::"RBF Run Modify", I1);
        Observer.Observe('modify/ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('modify/error');
        G.Get(1);
        Observer.Observe('row1after/row3', Rel(G.SystemRowVersion, R[3]));
        Observer.Observe('row1after/row1', Rel(G.SystemRowVersion, R[1]));
        Observer.Observe('row1after/name', G.Name);
    end;

    // Cells P9: three plain Inserts rolled back (Flush: a Get of the table before the rollback), by an asserterror or a failing
    // Codeunit.Run. Then one plain Insert and a Get. The offsets are to LastUsedRowVersion() read before the rolled back Inserts.
    procedure Rollback(var Observer: Codeunit "Probe Observer"; ByRun: Boolean; Flush: Boolean)
    var
        Row: Record "RBF Row";
        NextRow: Record "RBF Row";
        Seed: Record "RBF Third";
        Before: BigInteger;
        AfterRollback: BigInteger;
        I: Integer;
    begin
        Clean();
        Before := LastUsedRowVersion();
        if ByRun then begin
            if Flush then
                Seed.Id := 1;
            Observer.Observe('run', Format(Codeunit.Run(Codeunit::"RBF Run Fail", Seed)));
        end else begin
            asserterror
            begin
                for I := 1 to 3 do begin
                    Row.Init();
                    Row.Id := I;
                    Row.Insert();
                end;
                if Flush then
                    Row.Get(1);
                Error('rolled back');
            end;
        end;
        ClearLastError();
        AfterRollback := LastUsedRowVersion();
        Observer.Observe('afterrollback-before', Diff(AfterRollback, Before));
        Observer.Observe('rows', Format(Row.Count()));
        NextRow.Id := 9;
        NextRow.Insert();
        NextRow.Get(9);
        Observer.Observe('next-before', Diff(NextRow.SystemRowVersion, Before));
        Observer.Observe('afternext-next', Diff(LastUsedRowVersion(), NextRow.SystemRowVersion));
    end;

    // Cells P10: rows of "RBF Row" in two companies and a row of "RBF Other" in this company. Sequence: letters A (T in this company), B (T in the
    // other company), U (Other in this company), each with its id (A1 B2 U1 A3), a counter Modify after each. Read: '' none, 'A' a Get of
    // an A row before the marker. Then the marker and a Commit(); the order of the versions and the span are observed.
    procedure Companies(var Observer: Codeunit "Probe Observer"; Sequence: Text; Read: Text)
    var
        A: Record "RBF Row";
        B: Record "RBF Row";
        U: Record "RBF Other";
        G: Record "RBF Row";
        GB: Record "RBF Row";
        GU: Record "RBF Other";
        OtherName: Text;
        Labels: List of [Text];
        Versions: List of [BigInteger];
        Order: Text;
        Offsets: Text;
        Lowest: Integer;
        I: Integer;
        J: Integer;
        Lbl: Text;
        Id: Integer;
        Value: BigInteger;
        First: BigInteger;
        Last: BigInteger;
        AfterCommit: BigInteger;
    begin
        Clean();
        OtherName := OtherCompany();
        Observer.Observe('other-company', Format(OtherName <> ''));
        if OtherName = '' then
            exit;
        B.ChangeCompany(OtherName);
        for I := 1 to StrLen(Sequence) div 2 do begin
            Lbl := CopyStr(Sequence, I * 2 - 1, 2);
            Evaluate(Id, CopyStr(Lbl, 2, 1));
            Labels.Add(Lbl);
            case CopyStr(Lbl, 1, 1) of
                'A':
                    InsertRow(A, Id);
                'B':
                    begin
                        B.Init();
                        B.Id := Id;
                        B.Insert();
                        NextCode();
                    end;
                'U':
                    begin
                        U.Init();
                        U.Id := Id;
                        U.Insert();
                        NextCode();
                    end;
            end;
        end;
        if Read = 'A' then begin
            Observer.Observe('read/found', Format(G.Get(1)));
        end;
        NextCode();
        Commit();
        AfterCommit := LastUsedRowVersion();
        for I := 1 to Labels.Count() do begin
            Lbl := Labels.Get(I);
            Evaluate(Id, CopyStr(Lbl, 2, 1));
            case CopyStr(Lbl, 1, 1) of
                'A':
                    begin
                        G.Get(Id);
                        Versions.Add(G.SystemRowVersion);
                    end;
                'B':
                    begin
                        GB.ChangeCompany(OtherName);
                        GB.Get(Id);
                        Versions.Add(GB.SystemRowVersion);
                    end;
                'U':
                    begin
                        GU.Get(Id);
                        Versions.Add(GU.SystemRowVersion);
                    end;
            end;
        end;
        for I := 1 to Versions.Count() do
            Offsets += Labels.Get(I) + '=' + Diff(Versions.Get(I), CounterVersion()) + ' ';
        // the labels sorted by version
        while Labels.Count() > 0 do begin
            Lowest := 1;
            for J := 2 to Labels.Count() do
                if Versions.Get(J) < Versions.Get(Lowest) then
                    Lowest := J;
            Order += Labels.Get(Lowest) + ' ';
            Value := Versions.Get(Lowest);
            if First = 0 then
                First := Value;
            Last := Value;
            Labels.RemoveAt(Lowest);
            Versions.RemoveAt(Lowest);
        end;
        Observer.Observe('offsets', Offsets);
        Observer.Observe('order', Order);
        Observer.Observe('last-first', Diff(Last, First));
        Observer.Observe('first-counter', Diff(First, CounterVersion()));
        Observer.Observe('aftercommit-last', Diff(AfterCommit, CounterVersion()));
    end;

    // Cell P14: rows of three tables pending, one Commit(). Sequence: letters T ("RBF Row"), U ("RBF Other"), V ("RBF Third") with an id (U1 V1 T1 ...).
    procedure Tables(var Observer: Codeunit "Probe Observer"; Sequence: Text)
    var
        T: Record "RBF Row";
        U: Record "RBF Other";
        V: Record "RBF Third";
        GT: Record "RBF Row";
        GU: Record "RBF Other";
        GV: Record "RBF Third";
        Labels: List of [Text];
        Versions: List of [BigInteger];
        Order: Text;
        Offsets: Text;
        Lowest: Integer;
        I: Integer;
        J: Integer;
        Lbl: Text;
        Id: Integer;
        First: BigInteger;
        Last: BigInteger;
    begin
        Clean();
        for I := 1 to StrLen(Sequence) div 2 do begin
            Lbl := CopyStr(Sequence, I * 2 - 1, 2);
            Evaluate(Id, CopyStr(Lbl, 2, 1));
            Labels.Add(Lbl);
            case CopyStr(Lbl, 1, 1) of
                'T':
                    InsertRow(T, Id);
                'U':
                    begin
                        U.Init();
                        U.Id := Id;
                        U.Insert();
                        NextCode();
                    end;
                'V':
                    begin
                        V.Init();
                        V.Id := Id;
                        V.Insert();
                        NextCode();
                    end;
            end;
        end;
        NextCode();
        Commit();
        for I := 1 to Labels.Count() do begin
            Lbl := Labels.Get(I);
            Evaluate(Id, CopyStr(Lbl, 2, 1));
            case CopyStr(Lbl, 1, 1) of
                'T':
                    begin
                        GT.Get(Id);
                        Versions.Add(GT.SystemRowVersion);
                    end;
                'U':
                    begin
                        GU.Get(Id);
                        Versions.Add(GU.SystemRowVersion);
                    end;
                'V':
                    begin
                        GV.Get(Id);
                        Versions.Add(GV.SystemRowVersion);
                    end;
            end;
        end;
        for I := 1 to Versions.Count() do
            Offsets += Labels.Get(I) + '=' + Diff(Versions.Get(I), CounterVersion()) + ' ';
        while Labels.Count() > 0 do begin
            Lowest := 1;
            for J := 2 to Labels.Count() do
                if Versions.Get(J) < Versions.Get(Lowest) then
                    Lowest := J;
            Order += Labels.Get(Lowest) + ' ';
            if First = 0 then
                First := Versions.Get(Lowest);
            Last := Versions.Get(Lowest);
            Labels.RemoveAt(Lowest);
            Versions.RemoveAt(Lowest);
        end;
        Observer.Observe('offsets', Offsets);
        Observer.Observe('order', Order);
        Observer.Observe('last-first', Diff(Last, First));
        Observer.Observe('first-counter', Diff(First, CounterVersion()));
    end;

    // Cell P11: three plain Inserts of "RBF Row" with Parent Id 1 (counter Modify after each), then a Rename of the committed parent 1 to 2.
    procedure RenameParent(var Observer: Codeunit "Probe Observer")
    var
        I1: Record "RBF Row";
        I2: Record "RBF Row";
        I3: Record "RBF Row";
        Parent: Record "RBF Parent";
        G: Record "RBF Row";
        ParentRv: BigInteger;
        R: array[3] of BigInteger;
    begin
        Clean();
        InsertRowOfParent(I1, 1, 1);
        InsertRowOfParent(I2, 2, 1);
        InsertRowOfParent(I3, 3, 1);
        Parent.Get(1);
        Parent.Rename(2);
        Tail(Observer, 3, R);
        Parent.Get(2);
        ParentRv := Parent.SystemRowVersion;
        Observer.Observe('parent/row3', Rel(ParentRv, R[3]));
        Observer.Observe('parent-counter', Diff(ParentRv, CounterVersion()));
        G.Get(1);
        Observer.Observe('row1/parentid', Format(G."Parent Id"));
        G.Get(3);
        Observer.Observe('row3/parentid', Format(G."Parent Id"));
    end;

    // Cell P17: a plain Insert into a temporary "RBF Row" between pending Inserts of the real table.
    procedure TempBetween(var Observer: Codeunit "Probe Observer")
    var
        I1: Record "RBF Row";
        I2: Record "RBF Row";
        I3: Record "RBF Row";
        TempRow: Record "RBF Row" temporary;
        Before: BigInteger;
        R: array[3] of BigInteger;
    begin
        Clean();
        InsertRow(I1, 1);
        Before := LastUsedRowVersion();
        TempRow.Id := 77;
        TempRow.Insert();
        Observer.Observe('temp/last', Diff(LastUsedRowVersion(), Before));
        TempRow.Name := 'x';
        TempRow.Modify();
        Observer.Observe('tempmodify/last', Diff(LastUsedRowVersion(), Before));
        InsertRow(I2, 2);
        InsertRow(I3, 3);
        Tail(Observer, 3, R);
        Observer.Observe('temprow/rowlast', Rel(TempRow.SystemRowVersion, R[3]));
        Observer.Observe('temprow/0', Rel(TempRow.SystemRowVersion, 0));
    end;

    [TryFunction]
    local procedure TryAggregate(Which: Integer; var Holder: Record "RBF Holder")
    begin
        case Which of
            1:
                Holder.CalcFields(MaxRv);
            2:
                Holder.CalcFields(MinRv);
            3:
                Holder.CalcFields(SumRv);
        end;
    end;

    // Cell P18: after the three rows are sent (Commit()), a Max, Min and Sum FlowField over SystemRowVersion of "RBF Row": does the
    // CalcFields raise, and when it does not, how does the value relate to the rows.
    procedure Aggregates(var Observer: Codeunit "Probe Observer")
    var
        I1: Record "RBF Row";
        I2: Record "RBF Row";
        I3: Record "RBF Row";
        Holder: Record "RBF Holder";
        R: array[3] of BigInteger;
        Names: List of [Text];
        Ok: Boolean;
        Which: Integer;
    begin
        Clean();
        InsertThree(I1, I2, I3);
        Tail(Observer, 3, R);
        Holder.Get(1);
        Names.Add('max');
        Names.Add('min');
        Names.Add('sum');
        for Which := 1 to 3 do begin
            Ok := TryAggregate(Which, Holder);
            Observer.Observe(Names.Get(Which) + '/ok', Format(Ok));
            if not Ok then
                Observer.ObserveError(Names.Get(Which))
            else
                case Which of
                    1:
                        Observer.Observe('max/row3', Rel(Holder.MaxRv, R[3]));
                    2:
                        Observer.Observe('min/row1', Rel(Holder.MinRv, R[1]));
                    3:
                        Observer.Observe('sum/rows', Rel(Holder.SumRv, R[1] + R[2] + R[3]));
                end;
        end;
    end;
}

codeunit 76686 "RBF Bulk Flush"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure Control_NoStatement()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Control_NoStatement_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Control_NoStatement_Body(Observer);
        Observer.Verify();
    end;

    local procedure Control_NoStatement_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'none');
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
    end;

    [Test]
    procedure Query_OpenRead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Query_OpenRead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Query_OpenRead_Body(Observer);
        Observer.Verify();
    end;

    local procedure Query_OpenRead_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'query');
        Observer.Expect('query/rows', '3');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure Query_OtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Query_OtherTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Query_OtherTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure Query_OtherTable_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'queryother');
        Observer.Expect('query/rows', '1');
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
    end;

    [Test]
    procedure Query_ReadSystemRowVersion()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Query_ReadSystemRowVersion_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Query_ReadSystemRowVersion_Body(Observer);
        Observer.Verify();
    end;

    local procedure Query_ReadSystemRowVersion_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'queryrv');
        Observer.Expect('query/rows', '3');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
        Observer.Expect('query/rv-row1', 'same');
        Observer.Expect('query/rv-row3', 'less');
    end;

    [Test]
    procedure FlowField_Count()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FlowField_Count_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        FlowField_Count_Body(Observer);
        Observer.Verify();
    end;

    local procedure FlowField_Count_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'ffcount');
        Observer.Expect('holder/cnt', '3');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure FlowField_Sum()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FlowField_Sum_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        FlowField_Sum_Body(Observer);
        Observer.Verify();
    end;

    local procedure FlowField_Sum_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'ffsum');
        Observer.Expect('holder/total', '6');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure FlowField_Exist()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FlowField_Exist_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        FlowField_Exist_Body(Observer);
        Observer.Verify();
    end;

    local procedure FlowField_Exist_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'ffexist');
        Observer.Expect('holder/has', 'Yes');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure Subscriber_GetInEvent()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Subscriber_GetInEvent_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Subscriber_GetInEvent_Body(Observer);
        Observer.Verify();
    end;

    local procedure Subscriber_GetInEvent_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'subget');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '2');
    end;

    [Test]
    procedure Trigger_GetInOnValidate()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Trigger_GetInOnValidate_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Trigger_GetInOnValidate_Body(Observer);
        Observer.Verify();
    end;

    local procedure Trigger_GetInOnValidate_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'valget');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure CodeunitRun_GetInPlainRun()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            CodeunitRun_GetInPlainRun_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        CodeunitRun_GetInPlainRun_Body(Observer);
        Observer.Verify();
    end;

    local procedure CodeunitRun_GetInPlainRun_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'runget');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure TestPage_OpenViewFirstNext()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TestPage_OpenViewFirstNext_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        TestPage_OpenViewFirstNext_Body(Observer);
        Observer.Verify();
    end;

    local procedure TestPage_OpenViewFirstNext_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'pageopen');
        Observer.Expect('page/first', 'Yes');
        Observer.Expect('page/id1', '1');
        Observer.Expect('page/next', 'Yes');
        Observer.Expect('page/id2', '2');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure TestPage_GoToRecord()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TestPage_GoToRecord_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        TestPage_GoToRecord_Body(Observer);
        Observer.Verify();
    end;

    local procedure TestPage_GoToRecord_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'pagegoto');
        Observer.Expect('page/goto', 'Yes');
        Observer.Expect('page/id', '2');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure Report_SaveAsXml()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Report_SaveAsXml_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Report_SaveAsXml_Body(Observer);
        Observer.Verify();
    end;

    local procedure Report_SaveAsXml_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'report');
        Observer.Expect('report/rows', '3');
        Observer.Expect('row1/counter', 'less');
        Observer.Expect('row2/row1', 'greater');
        Observer.Expect('row3/row2', 'greater');
        Observer.Expect('aftercommit/rowlast', 'greater');
    end;

    [Test]
    procedure XmlPort_Export()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            XmlPort_Export_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        XmlPort_Export_Body(Observer);
        Observer.Verify();
    end;

    local procedure XmlPort_Export_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'xmlport');
        Observer.Expect('xmlport/rows', '3');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure TableRelation_ValidateRowId()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TableRelation_ValidateRowId_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        TableRelation_ValidateRowId_Body(Observer);
        Observer.Verify();
    end;

    local procedure TableRelation_ValidateRowId_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'relvalidate');
        Observer.Expect('holder/rowid', '1');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure LockTable_AloneAfterInserts()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            LockTable_AloneAfterInserts_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        LockTable_AloneAfterInserts_Body(Observer);
        Observer.Verify();
    end;

    local procedure LockTable_AloneAfterInserts_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'locktable');
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
    end;

    [Test]
    procedure SetLoadFields_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            SetLoadFields_FindFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        SetLoadFields_FindFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure SetLoadFields_FindFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'loadfind');
        Observer.Expect('read/found', 'Yes');
        Observer.Expect('read/id', '1');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure SetLoadFields_Get()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            SetLoadFields_Get_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        SetLoadFields_Get_Body(Observer);
        Observer.Verify();
    end;

    local procedure SetLoadFields_Get_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'loadget');
        Observer.Expect('read/found', 'Yes');
        Observer.Expect('read/id', '2');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure FindEqual_ThenNext()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FindEqual_ThenNext_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        FindEqual_ThenNext_Body(Observer);
        Observer.Verify();
    end;

    local procedure FindEqual_ThenNext_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'findeqnext');
        Observer.Expect('find/found', 'Yes');
        Observer.Expect('find/id', '2');
        Observer.Expect('next/count', '1');
        Observer.Expect('next/id', '3');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure FindMinus_ThenNext()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            FindMinus_ThenNext_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        FindMinus_ThenNext_Body(Observer);
        Observer.Verify();
    end;

    local procedure FindMinus_ThenNext_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'findminusnext');
        Observer.Expect('find/found', 'Yes');
        Observer.Expect('find/id', '1');
        Observer.Expect('next/count', '1');
        Observer.Expect('next/id', '2');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure ModifyAll_MatchingNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            ModifyAll_MatchingNoRow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        ModifyAll_MatchingNoRow_Body(Observer);
        Observer.Verify();
    end;

    local procedure ModifyAll_MatchingNoRow_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'modifyallnone');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;

    [Test]
    procedure DeleteAll_MatchingNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            DeleteAll_MatchingNoRow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        DeleteAll_MatchingNoRow_Body(Observer);
        Observer.Verify();
    end;

    local procedure DeleteAll_MatchingNoRow_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Statement(Observer, 'deleteallnone');
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
    end;
}

codeunit 76687 "RBF Bulk Flush Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure CopyOfBuffer_Assign_ReadCopyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            CopyOfBuffer_Assign_ReadCopyFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        CopyOfBuffer_Assign_ReadCopyFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure CopyOfBuffer_Assign_ReadCopyFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.CopyOfBuffer(Observer, false, true);
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
        Observer.Expect('copyread/row1', 'greater');
        Observer.Expect('copyread/row3', 'same');
        Observer.Expect('copyread/0', 'greater');
        Observer.Expect('copynow/row1', 'greater');
        Observer.Expect('copynow/row3', 'same');
        Observer.Expect('copynow/buffer1', 'same');
        Observer.Expect('buffer1/row3', 'same');
        Observer.Expect('stored1/row1', 'same');
    end;

    [Test]
    procedure CopyOfBuffer_Assign_ReadAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            CopyOfBuffer_Assign_ReadAfterCommit_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        CopyOfBuffer_Assign_ReadAfterCommit_Body(Observer);
        Observer.Verify();
    end;

    local procedure CopyOfBuffer_Assign_ReadAfterCommit_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.CopyOfBuffer(Observer, false, false);
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
        Observer.Expect('copynow/row1', 'greater');
        Observer.Expect('copynow/row3', 'same');
        Observer.Expect('copynow/buffer1', 'same');
        Observer.Expect('buffer1/row3', 'same');
        Observer.Expect('stored1/row1', 'same');
    end;

    [Test]
    procedure CopyOfBuffer_CopyMethod_ReadCopyFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            CopyOfBuffer_CopyMethod_ReadCopyFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        CopyOfBuffer_CopyMethod_ReadCopyFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure CopyOfBuffer_CopyMethod_ReadCopyFirst_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.CopyOfBuffer(Observer, true, true);
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
        Observer.Expect('copyread/row1', 'greater');
        Observer.Expect('copyread/row3', 'same');
        Observer.Expect('copyread/0', 'greater');
        Observer.Expect('copynow/row1', 'greater');
        Observer.Expect('copynow/row3', 'same');
        Observer.Expect('copynow/buffer1', 'same');
        Observer.Expect('buffer1/row3', 'same');
        Observer.Expect('stored1/row1', 'same');
    end;

    [Test]
    procedure CopyOfBuffer_CopyMethod_ReadAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            CopyOfBuffer_CopyMethod_ReadAfterCommit_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        CopyOfBuffer_CopyMethod_ReadAfterCommit_Body(Observer);
        Observer.Verify();
    end;

    local procedure CopyOfBuffer_CopyMethod_ReadAfterCommit_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.CopyOfBuffer(Observer, true, false);
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
        Observer.Expect('copynow/row1', 'greater');
        Observer.Expect('copynow/row3', 'same');
        Observer.Expect('copynow/buffer1', 'same');
        Observer.Expect('buffer1/row3', 'same');
        Observer.Expect('stored1/row1', 'same');
    end;

    [Test]
    procedure BufferRead_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            BufferRead_ThreeRows_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        BufferRead_ThreeRows_Body(Observer);
        Observer.Verify();
    end;

    local procedure BufferRead_ThreeRows_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.BufferRead(Observer, 3, false);
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
        Observer.Expect('buffer/row1', 'greater');
        Observer.Expect('buffer/rowlast', 'same');
        Observer.Expect('buffer/0', 'greater');
    end;

    [Test]
    procedure BufferRead_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            BufferRead_TwoRows_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        BufferRead_TwoRows_Body(Observer);
        Observer.Verify();
    end;

    local procedure BufferRead_TwoRows_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.BufferRead(Observer, 2, false);
        Observer.Expect('row1-counter', '-2');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('aftercommit-rowlast', '1');
        Observer.Expect('buffer/row1', 'greater');
        Observer.Expect('buffer/rowlast', 'same');
        Observer.Expect('buffer/0', 'greater');
    end;

    [Test]
    procedure BufferRead_TwoRowsAndOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            BufferRead_TwoRowsAndOtherTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        BufferRead_TwoRowsAndOtherTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure BufferRead_TwoRowsAndOtherTable_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.BufferRead(Observer, 2, true);
        Observer.Expect('row1-counter', '-2');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('aftercommit-rowlast', '2');
        Observer.Expect('buffer/row1', 'greater');
        Observer.Expect('buffer/rowlast', 'same');
        Observer.Expect('buffer/0', 'greater');
        Observer.Expect('other/counter', '1');
        Observer.Expect('other/rowlast', 'greater');
    end;

    [Test]
    procedure CommitThenModify_FirstBuffer()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            CommitThenModify_FirstBuffer_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        CommitThenModify_FirstBuffer_Body(Observer);
        Observer.Verify();
    end;

    local procedure CommitThenModify_FirstBuffer_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.CommitThenModify(Observer);
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
        Observer.Expect('buffer1/row3', 'same');
        Observer.Expect('modify/ok', 'Yes');
        Observer.Expect('row1after/row3', 'greater');
        Observer.Expect('row1after/row1', 'greater');
        Observer.Expect('row1after/name', 'changed');
    end;

    [Test]
    procedure Rollback_AssertErrorPending()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Rollback_AssertErrorPending_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Rollback_AssertErrorPending_Body(Observer);
        Observer.Verify();
    end;

    local procedure Rollback_AssertErrorPending_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Rollback(Observer, false, false);
        Observer.Expect('afterrollback-before', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('next-before', '1');
        Observer.Expect('afternext-next', '0');
    end;

    [Test]
    procedure Rollback_AssertErrorAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Rollback_AssertErrorAfterRead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Rollback_AssertErrorAfterRead_Body(Observer);
        Observer.Verify();
    end;

    local procedure Rollback_AssertErrorAfterRead_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Rollback(Observer, false, true);
        Observer.Expect('afterrollback-before', '3');
        Observer.Expect('rows', '0');
        Observer.Expect('next-before', '4');
        Observer.Expect('afternext-next', '0');
    end;

    [Test]
    procedure Rollback_FailedRunPending()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Rollback_FailedRunPending_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Rollback_FailedRunPending_Body(Observer);
        Observer.Verify();
    end;

    local procedure Rollback_FailedRunPending_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Rollback(Observer, true, false);
        Observer.Expect('run', 'No');
        Observer.Expect('afterrollback-before', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('next-before', '1');
        Observer.Expect('afternext-next', '0');
    end;

    [Test]
    procedure Rollback_FailedRunAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Rollback_FailedRunAfterRead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Rollback_FailedRunAfterRead_Body(Observer);
        Observer.Verify();
    end;

    local procedure Rollback_FailedRunAfterRead_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Rollback(Observer, true, true);
        Observer.Expect('run', 'No');
        Observer.Expect('afterrollback-before', '3');
        Observer.Expect('rows', '0');
        Observer.Expect('next-before', '4');
        Observer.Expect('afternext-next', '0');
    end;

    [Test]
    procedure Companies_ThisThenOther()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Companies_ThisThenOther_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Companies_ThisThenOther_Body(Observer);
        Observer.Verify();
    end;

    local procedure Companies_ThisThenOther_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Companies(Observer, 'A1B2', '');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('offsets', 'A1=-2 B2=1 ');
        Observer.Expect('order', 'A1 B2 ');
        Observer.Expect('last-first', '3');
        Observer.Expect('first-counter', '-2');
        Observer.Expect('aftercommit-last', '1');
    end;

    [Test]
    procedure Companies_OtherThenThis()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Companies_OtherThenThis_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Companies_OtherThenThis_Body(Observer);
        Observer.Verify();
    end;

    local procedure Companies_OtherThenThis_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Companies(Observer, 'B2A1', '');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('offsets', 'B2=-2 A1=1 ');
        Observer.Expect('order', 'B2 A1 ');
        Observer.Expect('last-first', '3');
        Observer.Expect('first-counter', '-2');
        Observer.Expect('aftercommit-last', '1');
    end;

    [Test]
    procedure Companies_ThisOtherThis()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Companies_ThisOtherThis_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Companies_ThisOtherThis_Body(Observer);
        Observer.Verify();
    end;

    local procedure Companies_ThisOtherThis_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Companies(Observer, 'A1B2A3', '');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('offsets', 'A1=-4 B2=-2 A3=1 ');
        Observer.Expect('order', 'A1 B2 A3 ');
        Observer.Expect('last-first', '5');
        Observer.Expect('first-counter', '-4');
        Observer.Expect('aftercommit-last', '1');
    end;

    [Test]
    procedure Companies_ThisThenOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Companies_ThisThenOtherTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Companies_ThisThenOtherTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure Companies_ThisThenOtherTable_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Companies(Observer, 'A1U1', '');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('offsets', 'A1=1 U1=2 ');
        Observer.Expect('order', 'A1 U1 ');
        Observer.Expect('last-first', '1');
        Observer.Expect('first-counter', '1');
        Observer.Expect('aftercommit-last', '2');
    end;

    [Test]
    procedure Companies_ThisOtherCompanyOtherTableThis()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Companies_ThisOtherCompanyOtherTableThis_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Companies_ThisOtherCompanyOtherTableThis_Body(Observer);
        Observer.Verify();
    end;

    local procedure Companies_ThisOtherCompanyOtherTableThis_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Companies(Observer, 'A1B2U1A3', '');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('offsets', 'A1=-5 B2=-3 U1=1 A3=2 ');
        Observer.Expect('order', 'A1 B2 U1 A3 ');
        Observer.Expect('last-first', '7');
        Observer.Expect('first-counter', '-5');
        Observer.Expect('aftercommit-last', '2');
    end;

    [Test]
    procedure Companies_ReadThisCompanyWhileOtherPending()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Companies_ReadThisCompanyWhileOtherPending_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Companies_ReadThisCompanyWhileOtherPending_Body(Observer);
        Observer.Verify();
    end;

    local procedure Companies_ReadThisCompanyWhileOtherPending_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Companies(Observer, 'A1B2', 'A');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('read/found', 'Yes');
        Observer.Expect('offsets', 'A1=-3 B2=-1 ');
        Observer.Expect('order', 'A1 B2 ');
        Observer.Expect('last-first', '2');
        Observer.Expect('first-counter', '-3');
        Observer.Expect('aftercommit-last', '0');
    end;

    [Test]
    procedure Tables_ThreeTablesUVT()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Tables_ThreeTablesUVT_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Tables_ThreeTablesUVT_Body(Observer);
        Observer.Verify();
    end;

    local procedure Tables_ThreeTablesUVT_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Tables(Observer, 'U1V1T1T2V2U2');
        Observer.Expect('offsets', 'U1=1 V1=3 T1=5 T2=6 V2=4 U2=2 ');
        Observer.Expect('order', 'U1 U2 V1 V2 T1 T2 ');
        Observer.Expect('last-first', '5');
        Observer.Expect('first-counter', '1');
    end;

    [Test]
    procedure Tables_ThreeTablesTVU()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Tables_ThreeTablesTVU_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Tables_ThreeTablesTVU_Body(Observer);
        Observer.Verify();
    end;

    local procedure Tables_ThreeTablesTVU_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Tables(Observer, 'T1V1U1U2V2T2');
        Observer.Expect('offsets', 'T1=1 V1=3 U1=5 U2=6 V2=4 T2=2 ');
        Observer.Expect('order', 'T1 T2 V1 V2 U1 U2 ');
        Observer.Expect('last-first', '5');
        Observer.Expect('first-counter', '1');
    end;

    [Test]
    procedure Rename_ParentWithPendingChildren()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Rename_ParentWithPendingChildren_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Rename_ParentWithPendingChildren_Body(Observer);
        Observer.Verify();
    end;

    local procedure Rename_ParentWithPendingChildren_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.RenameParent(Observer);
        Observer.Expect('row1-counter', '-3');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '1');
        Observer.Expect('parent/row3', 'less');
        Observer.Expect('parent-counter', '-7');
        Observer.Expect('row1/parentid', '2');
        Observer.Expect('row3/parentid', '2');
    end;

    [Test]
    procedure TempInsert_BetweenPendingInserts()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TempInsert_BetweenPendingInserts_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        TempInsert_BetweenPendingInserts_Body(Observer);
        Observer.Verify();
    end;

    local procedure TempInsert_BetweenPendingInserts_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.TempBetween(Observer);
        Observer.Expect('temp/last', '0');
        Observer.Expect('tempmodify/last', '0');
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
        Observer.Expect('temprow/rowlast', 'less');
        Observer.Expect('temprow/0', 'same');
    end;

    [Test]
    procedure Aggregates_MaxMinSumAfterSend()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Aggregates_MaxMinSumAfterSend_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Aggregates_MaxMinSumAfterSend_Body(Observer);
        Observer.Verify();
    end;

    local procedure Aggregates_MaxMinSumAfterSend_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Steps";
    begin
        Steps.Aggregates(Observer);
#if BC29PLUS
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
        Observer.Expect('max/ok', 'No');
        Observer.Expect('max|text', 'Table content in the RBF Holder table on SQL Server contains a value that is not compatible with the corresponding data type that is defined for the table.\\Field: MaxRv\Type: BigInteger\SQL type: timestamp\\The table design may have been changed outside Business Central.');
        Observer.Expect('max|code', 'NDBCS:IncompatibleSqlType');
        Observer.Expect('min/ok', 'No');
        Observer.Expect('min|text', 'Table content in the RBF Holder table on SQL Server contains a value that is not compatible with the corresponding data type that is defined for the table.\\Field: MinRv\Type: BigInteger\SQL type: timestamp\\The table design may have been changed outside Business Central.');
        Observer.Expect('min|code', 'NDBCS:IncompatibleSqlType');
        Observer.Expect('sum/ok', 'No');
        Observer.Expect('sum|text', 'Cannot calculate Sum or Average for the field SumRv in the RBF Holder table because it is not a numeric field (Decimal, BigInteger, Integer or Duration data type).');
        Observer.Expect('sum|code', 'DB:SumOnNoneNumeric');
#else
        Observer.Expect('row1-counter', '1');
        Observer.Expect('row2-row1', '1');
        Observer.Expect('row3-row2', '1');
        Observer.Expect('aftercommit-rowlast', '0');
        Observer.Expect('max/ok', 'Yes');
        Observer.Expect('max/row3', 'same');
        Observer.Expect('min/ok', 'Yes');
        Observer.Expect('min/row1', 'same');
        Observer.Expect('sum/ok', 'No');
        Observer.Expect('sum|text', 'Cannot calculate Sum or Average for the field SumRv in the RBF Holder table because it is not a numeric field (Decimal, BigInteger, Integer or Duration data type).');
        Observer.Expect('sum|code', 'DB:SumOnNoneNumeric');
#endif
    end;
}

// local object: the steps of the insert count, gap and duplicate cells. Offsets are versions relative to Mark, the LastUsedRowVersion() after Clean().
codeunit 76689 "RBF Bulk Steps"
{
    var
        Mark: BigInteger;
        Step: Text;

    local procedure Off(Value: BigInteger): Text
    begin
        exit(Format(Value - Mark, 0, 9));
    end;

    local procedure NextCode()
    var
        Counter: Record "RBF Counter";
    begin
        Counter.Get(1);
        Counter.Last += 1;
        Counter.Modify();
    end;

    local procedure InsertRow(Id: Integer)
    var
        Row: Record "RBF Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Amount := Id;
        Row.Insert();
    end;

    local procedure Tail(var Observer: Codeunit "Probe Observer"; N: Integer)
    var
        G: Record "RBF Row";
        Counter: Record "RBF Counter";
        I: Integer;
    begin
        Observer.Observe('last-before-commit', Off(LastUsedRowVersion()));
        NextCode();
        Commit();
        Observer.Observe('aftercommit', Off(LastUsedRowVersion()));
        for I := 1 to N do begin
            G.Get(I);
            Observer.Observe('row' + Format(I), Off(G.SystemRowVersion));
        end;
        Counter.Get(1);
        Observer.Observe('counter', Off(Counter.SystemRowVersion));
    end;

    // N plain Inserts of "RBF Row"; with a counter Modify after each when WithCounter. Observes LastUsedRowVersion() after each Insert.
    procedure Count(var Observer: Codeunit "Probe Observer"; N: Integer; WithCounter: Boolean)
    var
        Steps: Codeunit "RBF Steps";
        I: Integer;
    begin
        Steps.Clean();
        Mark := LastUsedRowVersion();
        for I := 1 to N do begin
            InsertRow(I);
            if WithCounter then
                NextCode();
            Observer.Observe('last-after-insert' + Format(I), Off(LastUsedRowVersion()));
        end;
        Tail(Observer, N);
    end;

    // Versions handed out by other tables between the first waiting Insert and the send: three counter Modifies after row 1, one after row 2,
    // for 'holdermod' also a Modify of the committed "RBF Holder" row after row 2; row 3; then the send by a Get of row 1 or by the Commit().
    procedure Gap(var Observer: Codeunit "Probe Observer"; Send: Text)
    var
        Steps: Codeunit "RBF Steps";
        Holder: Record "RBF Holder";
        G: Record "RBF Row";
    begin
        Steps.Clean();
        Mark := LastUsedRowVersion();
        InsertRow(1);
        NextCode();
        NextCode();
        NextCode();
        InsertRow(2);
        NextCode();
        if Send = 'holdermod' then begin
            Holder.Get(1);
            Holder."Row Id" := 5;
            Holder.Modify();
        end;
        InsertRow(3);
        Observer.Observe('last-before-send', Off(LastUsedRowVersion()));
        if Send <> 'commit' then begin
            G.Get(1);
            Observer.Observe('last-after-get', Off(LastUsedRowVersion()));
        end;
        Tail(Observer, 3);
        if Send = 'holdermod' then begin
            Holder.Get(1);
            Observer.Observe('holder', Off(Holder.SystemRowVersion));
        end;
    end;

    local procedure DupRun(Kind: Text)
    var
        A: Record "RBF Row";
        B: Record "RBF Row";
        U: Record "RBF Other";
        G: Record "RBF Row";
        Steps: Codeunit "RBF Steps";
    begin
        Step := 'dupA';
        A.Init();
        A.Id := 1;
        A.Insert();
        Step := 'afterdupA';
        case Kind of
            'otherco':
                begin
                    B.ChangeCompany(Steps.OtherCompany());
                    B.Init();
                    B.Id := 5;
                    B.Insert();
                end;
            'otherun':
                begin
                    B.ChangeCompany(Steps.OtherCompany());
                    U.ChangeCompany(Steps.OtherCompany());
                    U.Init();
                    U.Id := 5;
                    U.Insert();
                end;
            'readother':
                begin
                    B.ChangeCompany(Steps.OtherCompany());
                    if B.FindFirst() then;
                end;
            'othertable':
                begin
                    U.Init();
                    U.Id := 5;
                    U.Insert();
                end;
            'get':
                if G.Get(1) then;
            'commit':
                ;
        end;
        Step := 'afterstmt';
        Commit();
        Step := 'aftercommit';
        Error('end-marker');
    end;

    // A committed row 1 of "RBF Row", then a second Insert of Id 1 (a duplicate, waiting), then the statement of the cell, then Commit().
    // Observes the last step reached, the error and the rows left.
    procedure Dup(var Observer: Codeunit "Probe Observer"; Kind: Text)
    var
        Steps: Codeunit "RBF Steps";
        A: Record "RBF Row";
        B: Record "RBF Row";
        U: Record "RBF Other";
        UThis: Record "RBF Other";
        OtherName: Text;
    begin
        Steps.Clean();
        OtherName := Steps.OtherCompany();
        Observer.Observe('other-company', Format(OtherName <> ''));
        if (OtherName = '') and (Kind in ['otherco', 'otherun', 'readother']) then
            exit;
        A.Init();
        A.Id := 1;
        A.Insert();
        Commit();
        Step := '';
        asserterror DupRun(Kind);
        Observer.Observe('last-step', Step);
        Observer.ObserveError('error');
        Observer.Observe('rows-this-company', Format(A.Count()));
        if OtherName <> '' then begin
            B.ChangeCompany(OtherName);
            U.ChangeCompany(OtherName);
            Observer.Observe('rows-other-company', Format(B.Count()));
            Observer.Observe('other-rows-other-company', Format(U.Count()));
        end;
        Observer.Observe('other-rows-this-company', Format(UThis.Count()));
    end;
}

// Insert counts, gaps and duplicates: tests of the cells that follow RBF Steps. Each test runs its body up to four times (see RBF Bulk Flush).
codeunit 76690 "RBF Bulk Counts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure InsertCount_4_Counter()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_4_Counter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_4_Counter_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_4_Counter_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 4, true);
        Observer.Expect('last-after-insert1', '1');
        Observer.Expect('last-after-insert2', '2');
        Observer.Expect('last-after-insert3', '3');
        Observer.Expect('last-after-insert4', '4');
        Observer.Expect('last-before-commit', '4');
        Observer.Expect('aftercommit', '9');
        Observer.Expect('row1', '6');
        Observer.Expect('row2', '7');
        Observer.Expect('row3', '8');
        Observer.Expect('row4', '9');
        Observer.Expect('counter', '5');
    end;

    [Test]
    procedure InsertCount_4_Bare()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_4_Bare_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_4_Bare_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_4_Bare_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 4, false);
        Observer.Expect('last-after-insert1', '0');
        Observer.Expect('last-after-insert2', '0');
        Observer.Expect('last-after-insert3', '0');
        Observer.Expect('last-after-insert4', '0');
        Observer.Expect('last-before-commit', '0');
        Observer.Expect('aftercommit', '5');
        Observer.Expect('row1', '2');
        Observer.Expect('row2', '3');
        Observer.Expect('row3', '4');
        Observer.Expect('row4', '5');
        Observer.Expect('counter', '1');
    end;

    [Test]
    procedure InsertCount_5_Counter()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_5_Counter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_5_Counter_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_5_Counter_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 5, true);
        Observer.Expect('last-after-insert1', '1');
        Observer.Expect('last-after-insert2', '2');
        Observer.Expect('last-after-insert3', '3');
        Observer.Expect('last-after-insert4', '4');
        Observer.Expect('last-after-insert5', '10');
        Observer.Expect('last-before-commit', '10');
        Observer.Expect('aftercommit', '11');
        Observer.Expect('row1', '5');
        Observer.Expect('row2', '6');
        Observer.Expect('row3', '7');
        Observer.Expect('row4', '8');
        Observer.Expect('row5', '9');
        Observer.Expect('counter', '11');
    end;

    [Test]
    procedure InsertCount_5_Bare()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_5_Bare_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_5_Bare_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_5_Bare_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 5, false);
        Observer.Expect('last-after-insert1', '0');
        Observer.Expect('last-after-insert2', '0');
        Observer.Expect('last-after-insert3', '0');
        Observer.Expect('last-after-insert4', '0');
        Observer.Expect('last-after-insert5', '5');
        Observer.Expect('last-before-commit', '5');
        Observer.Expect('aftercommit', '6');
        Observer.Expect('row1', '1');
        Observer.Expect('row2', '2');
        Observer.Expect('row3', '3');
        Observer.Expect('row4', '4');
        Observer.Expect('row5', '5');
        Observer.Expect('counter', '6');
    end;

    [Test]
    procedure InsertCount_6_Counter()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_6_Counter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_6_Counter_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_6_Counter_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 6, true);
        Observer.Expect('last-after-insert1', '1');
        Observer.Expect('last-after-insert2', '2');
        Observer.Expect('last-after-insert3', '3');
        Observer.Expect('last-after-insert4', '4');
        Observer.Expect('last-after-insert5', '10');
        Observer.Expect('last-after-insert6', '11');
        Observer.Expect('last-before-commit', '11');
        Observer.Expect('aftercommit', '13');
        Observer.Expect('row1', '5');
        Observer.Expect('row2', '6');
        Observer.Expect('row3', '7');
        Observer.Expect('row4', '8');
        Observer.Expect('row5', '9');
        Observer.Expect('row6', '13');
        Observer.Expect('counter', '12');
    end;

    [Test]
    procedure InsertCount_6_Bare()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_6_Bare_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_6_Bare_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_6_Bare_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 6, false);
        Observer.Expect('last-after-insert1', '0');
        Observer.Expect('last-after-insert2', '0');
        Observer.Expect('last-after-insert3', '0');
        Observer.Expect('last-after-insert4', '0');
        Observer.Expect('last-after-insert5', '5');
        Observer.Expect('last-after-insert6', '5');
        Observer.Expect('last-before-commit', '5');
        Observer.Expect('aftercommit', '7');
        Observer.Expect('row1', '1');
        Observer.Expect('row2', '2');
        Observer.Expect('row3', '3');
        Observer.Expect('row4', '4');
        Observer.Expect('row5', '5');
        Observer.Expect('row6', '7');
        Observer.Expect('counter', '6');
    end;

    [Test]
    procedure InsertCount_7_Counter()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_7_Counter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_7_Counter_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_7_Counter_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 7, true);
        Observer.Expect('last-after-insert1', '1');
        Observer.Expect('last-after-insert2', '2');
        Observer.Expect('last-after-insert3', '3');
        Observer.Expect('last-after-insert4', '4');
        Observer.Expect('last-after-insert5', '10');
        Observer.Expect('last-after-insert6', '11');
        Observer.Expect('last-after-insert7', '12');
        Observer.Expect('last-before-commit', '12');
        Observer.Expect('aftercommit', '15');
        Observer.Expect('row1', '5');
        Observer.Expect('row2', '6');
        Observer.Expect('row3', '7');
        Observer.Expect('row4', '8');
        Observer.Expect('row5', '9');
        Observer.Expect('row6', '14');
        Observer.Expect('row7', '15');
        Observer.Expect('counter', '13');
    end;

    [Test]
    procedure InsertCount_7_Bare()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_7_Bare_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_7_Bare_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_7_Bare_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 7, false);
        Observer.Expect('last-after-insert1', '0');
        Observer.Expect('last-after-insert2', '0');
        Observer.Expect('last-after-insert3', '0');
        Observer.Expect('last-after-insert4', '0');
        Observer.Expect('last-after-insert5', '5');
        Observer.Expect('last-after-insert6', '5');
        Observer.Expect('last-after-insert7', '5');
        Observer.Expect('last-before-commit', '5');
        Observer.Expect('aftercommit', '8');
        Observer.Expect('row1', '1');
        Observer.Expect('row2', '2');
        Observer.Expect('row3', '3');
        Observer.Expect('row4', '4');
        Observer.Expect('row5', '5');
        Observer.Expect('row6', '7');
        Observer.Expect('row7', '8');
        Observer.Expect('counter', '6');
    end;

    [Test]
    procedure InsertCount_10_Counter()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_10_Counter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_10_Counter_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_10_Counter_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 10, true);
        Observer.Expect('last-after-insert1', '1');
        Observer.Expect('last-after-insert2', '2');
        Observer.Expect('last-after-insert3', '3');
        Observer.Expect('last-after-insert4', '4');
        Observer.Expect('last-after-insert5', '10');
        Observer.Expect('last-after-insert6', '11');
        Observer.Expect('last-after-insert7', '12');
        Observer.Expect('last-after-insert8', '13');
        Observer.Expect('last-after-insert9', '14');
        Observer.Expect('last-after-insert10', '20');
        Observer.Expect('last-before-commit', '20');
        Observer.Expect('aftercommit', '21');
        Observer.Expect('row1', '5');
        Observer.Expect('row2', '6');
        Observer.Expect('row3', '7');
        Observer.Expect('row4', '8');
        Observer.Expect('row5', '9');
        Observer.Expect('row6', '15');
        Observer.Expect('row7', '16');
        Observer.Expect('row8', '17');
        Observer.Expect('row9', '18');
        Observer.Expect('row10', '19');
        Observer.Expect('counter', '21');
    end;

    [Test]
    procedure InsertCount_10_Bare()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_10_Bare_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_10_Bare_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_10_Bare_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 10, false);
        Observer.Expect('last-after-insert1', '0');
        Observer.Expect('last-after-insert2', '0');
        Observer.Expect('last-after-insert3', '0');
        Observer.Expect('last-after-insert4', '0');
        Observer.Expect('last-after-insert5', '5');
        Observer.Expect('last-after-insert6', '5');
        Observer.Expect('last-after-insert7', '5');
        Observer.Expect('last-after-insert8', '5');
        Observer.Expect('last-after-insert9', '5');
        Observer.Expect('last-after-insert10', '10');
        Observer.Expect('last-before-commit', '10');
        Observer.Expect('aftercommit', '11');
        Observer.Expect('row1', '1');
        Observer.Expect('row2', '2');
        Observer.Expect('row3', '3');
        Observer.Expect('row4', '4');
        Observer.Expect('row5', '5');
        Observer.Expect('row6', '6');
        Observer.Expect('row7', '7');
        Observer.Expect('row8', '8');
        Observer.Expect('row9', '9');
        Observer.Expect('row10', '10');
        Observer.Expect('counter', '11');
    end;

    [Test]
    procedure InsertCount_11_Counter()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_11_Counter_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_11_Counter_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_11_Counter_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 11, true);
        Observer.Expect('last-after-insert1', '1');
        Observer.Expect('last-after-insert2', '2');
        Observer.Expect('last-after-insert3', '3');
        Observer.Expect('last-after-insert4', '4');
        Observer.Expect('last-after-insert5', '10');
        Observer.Expect('last-after-insert6', '11');
        Observer.Expect('last-after-insert7', '12');
        Observer.Expect('last-after-insert8', '13');
        Observer.Expect('last-after-insert9', '14');
        Observer.Expect('last-after-insert10', '20');
        Observer.Expect('last-after-insert11', '21');
        Observer.Expect('last-before-commit', '21');
        Observer.Expect('aftercommit', '23');
        Observer.Expect('row1', '5');
        Observer.Expect('row2', '6');
        Observer.Expect('row3', '7');
        Observer.Expect('row4', '8');
        Observer.Expect('row5', '9');
        Observer.Expect('row6', '15');
        Observer.Expect('row7', '16');
        Observer.Expect('row8', '17');
        Observer.Expect('row9', '18');
        Observer.Expect('row10', '19');
        Observer.Expect('row11', '23');
        Observer.Expect('counter', '22');
    end;

    [Test]
    procedure InsertCount_11_Bare()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            InsertCount_11_Bare_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        InsertCount_11_Bare_Body(Observer);
        Observer.Verify();
    end;

    local procedure InsertCount_11_Bare_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Count(Observer, 11, false);
        Observer.Expect('last-after-insert1', '0');
        Observer.Expect('last-after-insert2', '0');
        Observer.Expect('last-after-insert3', '0');
        Observer.Expect('last-after-insert4', '0');
        Observer.Expect('last-after-insert5', '5');
        Observer.Expect('last-after-insert6', '5');
        Observer.Expect('last-after-insert7', '5');
        Observer.Expect('last-after-insert8', '5');
        Observer.Expect('last-after-insert9', '5');
        Observer.Expect('last-after-insert10', '10');
        Observer.Expect('last-after-insert11', '10');
        Observer.Expect('last-before-commit', '10');
        Observer.Expect('aftercommit', '12');
        Observer.Expect('row1', '1');
        Observer.Expect('row2', '2');
        Observer.Expect('row3', '3');
        Observer.Expect('row4', '4');
        Observer.Expect('row5', '5');
        Observer.Expect('row6', '6');
        Observer.Expect('row7', '7');
        Observer.Expect('row8', '8');
        Observer.Expect('row9', '9');
        Observer.Expect('row10', '10');
        Observer.Expect('row11', '12');
        Observer.Expect('counter', '11');
    end;

    [Test]
    procedure Gap_SendByGet()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Gap_SendByGet_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Gap_SendByGet_Body(Observer);
        Observer.Verify();
    end;

    local procedure Gap_SendByGet_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Gap(Observer, 'get');
        Observer.Expect('last-before-send', '4');
        Observer.Expect('last-after-get', '7');
        Observer.Expect('last-before-commit', '7');
        Observer.Expect('aftercommit', '8');
        Observer.Expect('row1', '5');
        Observer.Expect('row2', '6');
        Observer.Expect('row3', '7');
        Observer.Expect('counter', '8');
    end;

    [Test]
    procedure Gap_SendByCommit()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Gap_SendByCommit_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Gap_SendByCommit_Body(Observer);
        Observer.Verify();
    end;

    local procedure Gap_SendByCommit_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Gap(Observer, 'commit');
        Observer.Expect('last-before-send', '4');
        Observer.Expect('last-before-commit', '4');
        Observer.Expect('aftercommit', '8');
        Observer.Expect('row1', '6');
        Observer.Expect('row2', '7');
        Observer.Expect('row3', '8');
        Observer.Expect('counter', '5');
    end;

    [Test]
    procedure Gap_OtherTableModify_SendByGet()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Gap_OtherTableModify_SendByGet_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Gap_OtherTableModify_SendByGet_Body(Observer);
        Observer.Verify();
    end;

    local procedure Gap_OtherTableModify_SendByGet_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Gap(Observer, 'holdermod');
        Observer.Expect('last-before-send', '5');
        Observer.Expect('last-after-get', '8');
        Observer.Expect('last-before-commit', '8');
        Observer.Expect('aftercommit', '9');
        Observer.Expect('row1', '6');
        Observer.Expect('row2', '7');
        Observer.Expect('row3', '8');
        Observer.Expect('counter', '9');
        Observer.Expect('holder', '5');
    end;

    [Test]
    procedure Dup_ThenInsertOtherCompany()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Dup_ThenInsertOtherCompany_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Dup_ThenInsertOtherCompany_Body(Observer);
        Observer.Verify();
    end;

    local procedure Dup_ThenInsertOtherCompany_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Dup(Observer, 'otherco');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('last-step', 'afterdupA');
        Observer.Expect('error|text', 'The record in table RBF Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('error|code', 'DB:RecordExists');
        Observer.Expect('rows-this-company', '1');
        Observer.Expect('rows-other-company', '0');
        Observer.Expect('other-rows-other-company', '0');
        Observer.Expect('other-rows-this-company', '0');
    end;

    [Test]
    procedure Dup_ThenInsertOtherCompanyOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Dup_ThenInsertOtherCompanyOtherTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Dup_ThenInsertOtherCompanyOtherTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure Dup_ThenInsertOtherCompanyOtherTable_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Dup(Observer, 'otherun');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('last-step', 'afterdupA');
        Observer.Expect('error|text', 'The record in table RBF Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('error|code', 'DB:RecordExists');
        Observer.Expect('rows-this-company', '1');
        Observer.Expect('rows-other-company', '0');
        Observer.Expect('other-rows-other-company', '0');
        Observer.Expect('other-rows-this-company', '0');
    end;

    [Test]
    procedure Dup_ThenReadOtherCompany()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Dup_ThenReadOtherCompany_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Dup_ThenReadOtherCompany_Body(Observer);
        Observer.Verify();
    end;

    local procedure Dup_ThenReadOtherCompany_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Dup(Observer, 'readother');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('last-step', 'afterdupA');
        Observer.Expect('error|text', 'The record in table RBF Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('error|code', 'DB:RecordExists');
        Observer.Expect('rows-this-company', '1');
        Observer.Expect('rows-other-company', '0');
        Observer.Expect('other-rows-other-company', '0');
        Observer.Expect('other-rows-this-company', '0');
    end;

    [Test]
    procedure Dup_ThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Dup_ThenCommit_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Dup_ThenCommit_Body(Observer);
        Observer.Verify();
    end;

    local procedure Dup_ThenCommit_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Dup(Observer, 'commit');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('last-step', 'afterstmt');
        Observer.Expect('error|text', 'The record in table RBF Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('error|code', 'DB:RecordExists');
        Observer.Expect('rows-this-company', '1');
        Observer.Expect('rows-other-company', '0');
        Observer.Expect('other-rows-other-company', '0');
        Observer.Expect('other-rows-this-company', '0');
    end;

    [Test]
    procedure Dup_ThenInsertOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Dup_ThenInsertOtherTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Dup_ThenInsertOtherTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure Dup_ThenInsertOtherTable_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Dup(Observer, 'othertable');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('last-step', 'afterstmt');
        Observer.Expect('error|text', 'The record in table RBF Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('error|code', 'DB:RecordExists');
        Observer.Expect('rows-this-company', '1');
        Observer.Expect('rows-other-company', '0');
        Observer.Expect('other-rows-other-company', '0');
        Observer.Expect('other-rows-this-company', '0');
    end;

    [Test]
    procedure Dup_ThenGetSameCompany()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Dup_ThenGetSameCompany_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        // Verify() empties the observations and the expectations, so after a failed attempt the last check runs the body and the
        // Expect lines again.
        Clear(Observer);
        Dup_ThenGetSameCompany_Body(Observer);
        Observer.Verify();
    end;

    local procedure Dup_ThenGetSameCompany_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RBF Bulk Steps";
    begin
        Steps.Dup(Observer, 'get');
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('last-step', 'afterdupA');
        Observer.Expect('error|text', 'The record in table RBF Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('error|code', 'DB:RecordExists');
        Observer.Expect('rows-this-company', '1');
        Observer.Expect('rows-other-company', '0');
        Observer.Expect('other-rows-other-company', '0');
        Observer.Expect('other-rows-this-company', '0');
    end;

}
