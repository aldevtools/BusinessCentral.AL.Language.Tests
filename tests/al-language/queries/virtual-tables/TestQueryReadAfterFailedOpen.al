// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-read-method
// Scope: in-scope
// Facts: after an Open whose OnBeforeOpen raised, the query is not open: Read returns false, also when the filters were
//        changed while the query was open before, and when the open query was not read and not changed. A SaveAsCsv
//        whose OnBeforeOpen raised leaves the open query as it was: Read returns its first row.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

codeunit 61905 "VTQ Raise Switch"
{
    SingleInstance = true;

    var
        Raises: Boolean;
        Runs: Integer;

    procedure Reset()
    begin
        Raises := false;
        Runs := 0;
    end;

    procedure SetRaises(NewRaises: Boolean)
    begin
        Raises := NewRaises;
    end;

    procedure Hit()
    begin
        Runs += 1;
        if Raises then
            Error('boom');
    end;

    procedure Count(): Integer
    begin
        exit(Runs);
    end;
}

query 62010 "VTQ Col Raising"
{
    OrderBy = ascending(Id);
    elements { dataitem(Rows; "VTQ Col Row") { column(Id; Id) { } } }

    trigger OnBeforeOpen()
    var
        Sw: Codeunit "VTQ Raise Switch";
    begin
        Sw.Hit();
    end;
}

codeunit 61906 "Query Read After Failed Open"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Sw: Codeunit "VTQ Raise Switch";

    local procedure Start()
    var
        Row: Record "VTQ Col Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Insert();
        end;
        Sw.Reset();
        Commit();
        ClearLastError();
    end;

    local procedure FailOpen(var Q: Query "VTQ Col Raising")
    begin
        Sw.SetRaises(true);
        asserterror Q.Open();
        Assert.ExpectedError('boom');
    end;

    local procedure ReadAnswersNoTwice(var Q: Query "VTQ Col Raising"; Runs: Integer)
    begin
        Assert.IsFalse(Q.Read(), 'the first Read');
        Assert.IsFalse(Q.Read(), 'the second Read');
        Assert.AreEqual(Runs, Sw.Count(), 'runs of OnBeforeOpen');
    end;

    [Test]
    procedure Change_Read_Close_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.SetRange(Id, 3);
        Q.Close();
        FailOpen(Q);
        ReadAnswersNoTwice(Q, 2);
    end;

    [Test]
    procedure Change_Read_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.SetRange(Id, 3);
        FailOpen(Q);
        ReadAnswersNoTwice(Q, 2);
    end;

    [Test]
    procedure Change_Unread_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Q.SetRange(Id, 3);
        FailOpen(Q);
        ReadAnswersNoTwice(Q, 2);
    end;

    [Test]
    procedure NoChange_Unread_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        FailOpen(Q);
        ReadAnswersNoTwice(Q, 2);
    end;

    [Test]
    procedure NoChange_Unread_Save_FailOpen()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Sw.SetRaises(true);
        TempBlob.CreateOutStream(Out);
        asserterror Q.SaveAsCsv(Out);
        Assert.ExpectedError('boom');
        Assert.IsTrue(Q.Read(), 'the first row');
        Assert.AreEqual(1, Q.Id, '');
        Assert.IsTrue(Q.Read(), 'the second row');
        Assert.AreEqual(2, Sw.Count(), 'runs of OnBeforeOpen');
    end;

    [Test]
    procedure Change_Read_Close_ThenClose_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.SetRange(Id, 3);
        Q.Close();
        FailOpen(Q);
        Q.Close();
        ReadAnswersNoTwice(Q, 2);
    end;

    [Test]
    procedure Change_BeforeOpen_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.SetRange(Id, 3);
        FailOpen(Q);
        ReadAnswersNoTwice(Q, 1);
    end;

    [Test]
    procedure NoChange_Read_Close_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.Close();
        FailOpen(Q);
        ReadAnswersNoTwice(Q, 2);
    end;

    [Test]
    procedure NoChange_Read_FailOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Q.Read();
        FailOpen(Q);
        ReadAnswersNoTwice(Q, 2);
    end;

    [Test]
    procedure Change_Read_Close_FailOpen_GoodOpen()
    var
        Q: Query "VTQ Col Raising";
    begin
        Start();
        Q.Open();
        Q.Read();
        Q.SetRange(Id, 3);
        Q.Close();
        FailOpen(Q);
        Sw.SetRaises(false);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'the row the filter leaves');
        Assert.AreEqual(3, Q.Id, '');
        Assert.IsFalse(Q.Read(), '');
        Assert.AreEqual(3, Sw.Count(), 'runs of OnBeforeOpen');
    end;
}
