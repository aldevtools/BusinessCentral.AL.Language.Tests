// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 88520 and 88521, codeunits 88520 and 88521, page 88520, report 88520, xmlport 88520
// Probe: finds on SystemRowVersion over several rows that one transaction inserted before a later write of another table, after they are
// committed (AL Runner issue 10929; RowVersionCommittedRestampedFind.al pins one such row, this file pins several).
// Setup: the rows are inserted, the row of "RCM Other" is inserted and modified, then Commit(). OneSend: ids 50, 40, 30, 20, 10 in that
// order before one write of the other table. TwoSends: id 40, a write of the other table and Commit(), then id 20, a write and Commit().
// Afterwards id 25 is inserted and committed. The ids are chosen so that primary key order differs from insert order.
// Mark0 = LastUsedRowVersion() before the first Insert, Mark1 = LastUsedRowVersion() after the last Commit() before id 25.
// Every result lists the Ids in the order a find returns them, each followed by a dot.
// Measured on BC 28.5 (standalone app):
// - Committed rows of one or two sends are found by their row version like any other row: a filtered find returns primary key order, a find
//   sorted on SystemRowVersion returns insert order. A RecordRef, a page, a report and an XMLport answer like the Record.
// - A find from the place of a buffer that was read with Get starts at that row.
// - A find from the place of the buffer that did the Insert: for a row sent alone, and for the last row of a send, at that row. For the
//   first or a middle row of a send of several rows, above every row of that send.
// BC versions: 27+

// local object: the test commits and needs its own rows.
table 88520 "RCM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amount; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; SumIndexFields = Amount; }
        key(RowVer; SystemRowVersion) { SumIndexFields = Amount; }
    }
}

// local object: the other table whose write sends the waiting rows; the Blob receives the XMLport's output.
table 88521 "RCM Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; V; Integer) { }
        field(3; Output; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the filter the page, report and XMLport apply, and the Ids they return.
codeunit 88520 "RCM Collect"
{
    SingleInstance = true;

    var
        Shape: Text;
        Bound: BigInteger;
        Got: Text;

    procedure Init(NewShape: Text; NewBound: BigInteger)
    begin
        Shape := NewShape;
        Bound := NewBound;
        Got := '';
    end;

    procedure Apply(var Row: Record "RCM Row")
    begin
        if Shape = 'sorted' then
            Row.SetCurrentKey(SystemRowVersion)
        else
            Row.SetFilter(SystemRowVersion, '>%1', Bound);
    end;

    procedure Add(Id: Text)
    begin
        Got += Id + '.';
    end;

    procedure Result(): Text
    begin
        exit(Got);
    end;
}

// local object: the scenario steps and the Record finds, shared by every test.
codeunit 88521 "RCM Scenario"
{
    procedure OneSend(var Buf: Record "RCM Row"; BufId: Integer; var Mark0: BigInteger; var Mark1: BigInteger)
    begin
        Clear();
        Mark0 := LastUsedRowVersion();
        Insert(Buf, BufId, 50);
        Insert(Buf, BufId, 40);
        Insert(Buf, BufId, 30);
        Insert(Buf, BufId, 20);
        Insert(Buf, BufId, 10);
        Send(1);
        Finish(Mark1);
    end;

    procedure TwoSends(var Buf: Record "RCM Row"; BufId: Integer; var Mark0: BigInteger; var Mark1: BigInteger)
    begin
        Clear();
        Mark0 := LastUsedRowVersion();
        Insert(Buf, BufId, 40);
        Send(1);
        Insert(Buf, BufId, 20);
        Send(2);
        Finish(Mark1);
    end;

    local procedure Clear()
    var
        Row: Record "RCM Row";
        Other: Record "RCM Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Commit();
    end;

    local procedure Insert(var Buf: Record "RCM Row"; BufId: Integer; Id: Integer)
    var
        Row: Record "RCM Row";
    begin
        if Id = BufId then begin
            Buf.Init();
            Buf.Id := Id;
            Buf.Amount := Id;
            Buf.Insert();
        end else begin
            Row.Init();
            Row.Id := Id;
            Row.Amount := Id;
            Row.Insert();
        end;
    end;

    local procedure Send(OtherId: Integer)
    var
        Other: Record "RCM Other";
    begin
        Other.Id := OtherId;
        Other.Insert();
        Other.V := 1;
        Other.Modify();
        Commit();
    end;

    local procedure Finish(var Mark1: BigInteger)
    var
        Row: Record "RCM Row";
    begin
        Mark1 := LastUsedRowVersion();
        Row.Init();
        Row.Id := 25;
        Row.Amount := 25;
        Row.Insert();
        Commit();
    end;

    procedure Ids(var Row: Record "RCM Row"): Text
    var
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + '.';
            until Row.Next() = 0;
        exit(Result);
    end;

    procedure Finds(var Observer: Codeunit "Probe Observer"; Mark0: BigInteger)
    var
        Row: Record "RCM Row";
    begin
        Observer.Observe('unfiltered', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1', Mark0);
        Observer.Observe('>mark0', Ids(Row));
        Observer.Observe('count >mark0', Format(Row.Count()));
        Row.CalcSums(Amount);
        Observer.Observe('sum >mark0', Format(Row.Amount, 0, 9));
        Row.SetFilter(SystemRowVersion, '<=%1', Mark0);
        Observer.Observe('<=mark0', Ids(Row));
        Row.Reset();
        Row.SetCurrentKey(SystemRowVersion);
        Observer.Observe('sorted', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1', Mark0);
        Observer.Observe('sorted >mark0', Ids(Row));
    end;

    procedure FindsAtMark1(var Observer: Codeunit "Probe Observer"; Mark1: BigInteger)
    var
        Row: Record "RCM Row";
    begin
        Row.SetFilter(SystemRowVersion, '>%1', Mark1);
        Observer.Observe('>mark1', Ids(Row));
        Row.SetFilter(SystemRowVersion, '>%1', Mark1);
        Observer.Observe('count >mark1', Format(Row.Count()));
        Row.CalcSums(Amount);
        Observer.Observe('sum >mark1', Format(Row.Amount, 0, 9));
        Row.SetFilter(SystemRowVersion, '<=%1', Mark1);
        Observer.Observe('<=mark1', Ids(Row));
        Row.Reset();
        Row.SetCurrentKey(SystemRowVersion);
        Row.SetFilter(SystemRowVersion, '>%1', Mark1);
        Observer.Observe('sorted >mark1', Ids(Row));
        Row.SetFilter(SystemRowVersion, '<=%1', Mark1);
        Observer.Observe('sorted <=mark1', Ids(Row));
    end;

    // Each find starts from its own copy of Buf, sorted on SystemRowVersion.
    procedure FromBuffer(var Observer: Codeunit "Probe Observer"; var Buf: Record "RCM Row")
    var
        Row: Record "RCM Row";
        Steps: Integer;
    begin
        Row := Buf;
        Row.SetCurrentKey(SystemRowVersion);
        if Row.Find('=') then
            Observer.Observe('find =', Format(Row.Id))
        else
            Observer.Observe('find =', 'no');
        Row := Buf;
        if Row.Find('>') then
            Observer.Observe('find >', Format(Row.Id))
        else
            Observer.Observe('find >', 'no');
        Row := Buf;
        if Row.Find('<') then
            Observer.Observe('find <', Format(Row.Id))
        else
            Observer.Observe('find <', 'no');
        Row := Buf;
        Steps := Row.Next();
        Observer.Observe('next', Format(Steps) + ' ' + Format(Row.Id));
    end;
}

// local object: a page reads the rows.
page 88520 "RCM List"
{
    PageType = List;
    SourceTable = "RCM Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Collect: Codeunit "RCM Collect";
    begin
        Collect.Apply(Rec);
    end;
}

// local object: a report reads the rows.
report 88520 "RCM Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RCM Row")
        {
            trigger OnPreDataItem()
            var
                Collect: Codeunit "RCM Collect";
            begin
                Collect.Apply(Row);
            end;

            trigger OnAfterGetRecord()
            var
                Collect: Codeunit "RCM Collect";
            begin
                Collect.Add(Format(Row.Id));
            end;
        }
    }
}

// local object: an XMLport reads the rows.
xmlport 88520 "RCM Port"
{
    Direction = Export;
    Format = VariableText;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "RCM Row")
            {
                fieldelement(Id; Row.Id) { }

                trigger OnPreXmlItem()
                var
                    Collect: Codeunit "RCM Collect";
                begin
                    Collect.Apply(Row);
                end;

                trigger OnAfterGetRecord()
                var
                    Collect: Codeunit "RCM Collect";
                begin
                    Collect.Add(Format(Row.Id));
                end;
            }
        }
    }
}

codeunit 88522 "RCM Find Tests"
{
    Subtype = Test;

    [Test]
    procedure OneSend_FindsAndBounds()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 0, Mark0, Mark1);
        Scenario.Finds(Observer, Mark0);
        Observer.Expect('unfiltered', '10.20.25.30.40.50.');
        Observer.Expect('>mark0', '10.20.25.30.40.50.');
        Observer.Expect('count >mark0', '6');
        Observer.Expect('sum >mark0', '175');
        Observer.Expect('<=mark0', '');
        Observer.Expect('sorted', '50.40.30.20.10.25.');
        Observer.Expect('sorted >mark0', '50.40.30.20.10.25.');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_BoundsAtMark1()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 0, Mark0, Mark1);
        Scenario.FindsAtMark1(Observer, Mark1);
        Observer.Expect('>mark1', '25.');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('sum >mark1', '25');
        Observer.Expect('<=mark1', '10.20.30.40.50.');
        Observer.Expect('sorted >mark1', '25.');
        Observer.Expect('sorted <=mark1', '50.40.30.20.10.');
        Observer.Verify();
    end;

    [Test]
    procedure TwoSends_FindsAndBounds()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.TwoSends(Buf, 0, Mark0, Mark1);
        Scenario.Finds(Observer, Mark0);
        Observer.Expect('unfiltered', '20.25.40.');
        Observer.Expect('>mark0', '20.25.40.');
        Observer.Expect('count >mark0', '3');
        Observer.Expect('sum >mark0', '85');
        Observer.Expect('<=mark0', '');
        Observer.Expect('sorted', '40.20.25.');
        Observer.Expect('sorted >mark0', '40.20.25.');
        Observer.Verify();
    end;

    [Test]
    procedure TwoSends_BoundsAtMark1()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.TwoSends(Buf, 0, Mark0, Mark1);
        Scenario.FindsAtMark1(Observer, Mark1);
        Observer.Expect('>mark1', '25.');
        Observer.Expect('count >mark1', '1');
        Observer.Expect('sum >mark1', '25');
        Observer.Expect('<=mark1', '20.40.');
        Observer.Expect('sorted >mark1', '25.');
        Observer.Expect('sorted <=mark1', '40.20.');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_FromReadBuffer()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Read: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 0, Mark0, Mark1);
        Read.Get(50);
        Scenario.FromBuffer(Observer, Read);
        Observer.Expect('find =', '50');
        Observer.Expect('find >', '40');
        Observer.Expect('find <', 'no');
        Observer.Expect('next', '1 40');
        Observer.Verify();
    end;

    [Test]
    procedure TwoSends_FromInsertBuffer_SentAlone()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.TwoSends(Buf, 40, Mark0, Mark1);
        Scenario.FromBuffer(Observer, Buf);
        Observer.Expect('find =', '40');
        Observer.Expect('find >', '20');
        Observer.Expect('find <', 'no');
        Observer.Expect('next', '1 20');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_FromInsertBuffer_LastRow()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 10, Mark0, Mark1);
        Scenario.FromBuffer(Observer, Buf);
        Observer.Expect('find =', '10');
        Observer.Expect('find >', '25');
        Observer.Expect('find <', '20');
        Observer.Expect('next', '1 25');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_FromInsertBuffer_FirstRow()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 50, Mark0, Mark1);
        Scenario.FromBuffer(Observer, Buf);
        Observer.Expect('find =', 'no');
        Observer.Expect('find >', '25');
        Observer.Expect('find <', '10');
        Observer.Expect('next', '1 25');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_FromInsertBuffer_MiddleRow()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 30, Mark0, Mark1);
        Scenario.FromBuffer(Observer, Buf);
        Observer.Expect('find =', 'no');
        Observer.Expect('find >', '25');
        Observer.Expect('find <', '10');
        Observer.Expect('next', '1 25');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Scenario: Codeunit "RCM Scenario";
        Buf: Record "RCM Row";
        RecRef: RecordRef;
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 0, Mark0, Mark1);
        RecRef.Open(Database::"RCM Row");
        Observer.Observe('unfiltered', RefIds(RecRef));
        RecRef.Field(Buf.FieldNo(SystemRowVersion)).SetFilter('>%1', Mark0);
        Observer.Observe('>mark0', RefIds(RecRef));
        RecRef.Close();
        Observer.Expect('unfiltered', '10.20.25.30.40.50.');
        Observer.Expect('>mark0', '10.20.25.30.40.50.');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_Page()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Route(Observer, 'page', 'sorted');
        Route(Observer, 'page', '>mark0');
        Observer.Expect('page sorted', '50.40.30.20.10.25.');
        Observer.Expect('page >mark0', '10.20.25.30.40.50.');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Route(Observer, 'report', 'sorted');
        Route(Observer, 'report', '>mark0');
        Observer.Expect('report sorted', '50.40.30.20.10.25.');
        Observer.Expect('report >mark0', '10.20.25.30.40.50.');
        Observer.Verify();
    end;

    [Test]
    procedure OneSend_XmlPort()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Route(Observer, 'xmlport', 'sorted');
        Route(Observer, 'xmlport', '>mark0');
        Observer.Expect('xmlport sorted', '50.40.30.20.10.25.');
        Observer.Expect('xmlport >mark0', '10.20.25.30.40.50.');
        Observer.Verify();
    end;

    local procedure Route(var Observer: Codeunit "Probe Observer"; Reader: Text; Shape: Text)
    var
        Scenario: Codeunit "RCM Scenario";
        Collect: Codeunit "RCM Collect";
        Buf: Record "RCM Row";
        Holder: Record "RCM Other" temporary;
        List: TestPage "RCM List";
        Output: OutStream;
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        Scenario.OneSend(Buf, 0, Mark0, Mark1);
        Collect.Init(Shape, Mark0);
        case Reader of
            'page':
                begin
                    List.OpenView();
                    if List.First() then
                        repeat
                            Collect.Add(List.Id.Value());
                        until not List.Next();
                    List.Close();
                end;
            'report':
                Report.Run(Report::"RCM Report", false);
            'xmlport':
                begin
                    Holder.Output.CreateOutStream(Output);
                    Xmlport.Export(Xmlport::"RCM Port", Output);
                end;
        end;
        Observer.Observe(Reader + ' ' + Shape, Collect.Result());
    end;

    local procedure RefIds(var RecRef: RecordRef): Text
    var
        Result: Text;
    begin
        if RecRef.FindSet() then
            repeat
                Result += Format(RecRef.Field(1).Value) + '.';
            until RecRef.Next() = 0;
        exit(Result);
    end;
}
