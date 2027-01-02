// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-saveascsv-method
// Scope: in-scope
// Facts: a save of a query variable that is open leaves it without rows: the next Read returns false and a column has no
//        row until Open runs the query again. When OnBeforeOpen sets a filter in that save, Read raises the
//        metadata-changed error instead.
// Probe: every literal below was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

query 61965 "VTQ Open Plain"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Rows; "VTQ Save Row")
        {
            column(Id; Id) { }
            column(Name; Name) { }
        }
    }
}

query 61966 "VTQ Open Filtering"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Rows; "VTQ Save Row")
        {
            column(Id; Id) { }
            column(Name; Name) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        CurrQuery.SetRange(Id, 2, 3);
    end;
}

codeunit 61893 "Query Save While Open"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Start()
    var
        Row: Record "VTQ Save Row";
        Id: Integer;
    begin
        Row.DeleteAll();
        for Id := 1 to 3 do begin
            Row.Id := Id;
            Row.Name := 'N' + Format(Id);
            Row.Insert();
        end;
        Commit();
    end;

    local procedure ChangedError(): Text
    begin
        exit('The READ function is called on a query after query metadata has been changed by one of the following: SETFILTER, SETRANGE, SECURITYFILTERING, or TOPNUMBEROFROWS. After metadata changes, you must reopen the query by calling the OPEN function before calling the READ function.');
    end;

    local procedure NoRowError(): Text
    begin
        exit('You have not yet retrieved a data row for this query. The value for column ''Id'' can only be accessed after a row is retrieved with a call to the READ function.');
    end;

    [Test]
    procedure NoTrigger_ReadAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Assert.AreEqual(27, TempBlob.Length(), 'the save writes every row');
        Assert.IsFalse(Q.Read(), 'Read after the save');
    end;

    [Test]
    procedure NoTrigger_ColumnAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.AreEqual(1, Q.Id, 'the row before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        asserterror Error(Format(Q.Id));
        Assert.AreEqual(NoRowError(), GetLastErrorText(), 'column after the save');
    end;

    [Test]
    procedure NoTrigger_SaveBeforeTheFirstRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Assert.IsFalse(Q.Read(), 'Read after the save');
    end;

    [Test]
    procedure NoTrigger_OpenAgainAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Assert.IsTrue(Q.Open(), 'open again');
        Assert.IsTrue(Q.Read(), 'read');
        Assert.AreEqual(1, Q.Id, 'the first row');
    end;

    [Test]
    procedure NoTrigger_CloseAndOpenAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Q.Close();
        Assert.IsTrue(Q.Open(), 'open again');
        Assert.IsTrue(Q.Read(), 'read');
        Assert.AreEqual(1, Q.Id, 'the first row');
    end;

    [Test]
    procedure FilteringTrigger_ReadAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Assert.AreEqual(21, TempBlob.Length(), 'the save writes every row');
        asserterror Q.Read();
        Assert.AreEqual(ChangedError(), GetLastErrorText(), 'Read after the save');
    end;

    [Test]
    procedure FilteringTrigger_ColumnAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.AreEqual(2, Q.Id, 'the row before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        asserterror Error(Format(Q.Id));
        Assert.AreEqual(NoRowError(), GetLastErrorText(), 'column after the save');
    end;

    [Test]
    procedure FilteringTrigger_SaveBeforeTheFirstRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        asserterror Q.Read();
        Assert.AreEqual(ChangedError(), GetLastErrorText(), 'Read after the save');
    end;

    [Test]
    procedure FilteringTrigger_OpenAgainAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Assert.IsTrue(Q.Open(), 'open again');
        Assert.IsTrue(Q.Read(), 'read');
        Assert.AreEqual(2, Q.Id, 'the first row');
    end;

    [Test]
    procedure FilteringTrigger_CloseAndOpenAfterSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsCsv(Out), 'save');
        Q.Close();
        Assert.IsTrue(Q.Open(), 'open again');
        Assert.IsTrue(Q.Read(), 'read');
        Assert.AreEqual(2, Q.Id, 'the first row');
    end;

    [Test]
    procedure NoTrigger_ReadAfterXmlSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsXml(Out), 'save');
        Assert.AreEqual(1001, TempBlob.Length(), 'the save writes every row');
        Assert.IsFalse(Q.Read(), 'Read after the save');
    end;

    [Test]
    procedure FilteringTrigger_ReadAfterXmlSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsXml(Out), 'save');
        asserterror Q.Read();
        Assert.AreEqual(ChangedError(), GetLastErrorText(), 'Read after the save');
    end;

    [Test]
    procedure NoTrigger_ReadAfterJsonSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsJson(Out), 'save');
        Assert.AreEqual(64, TempBlob.Length(), 'the save writes every row');
        Assert.IsFalse(Q.Read(), 'Read after the save');
    end;

    [Test]
    procedure FilteringTrigger_ReadAfterJsonSave()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Q.SaveAsJson(Out), 'save');
        asserterror Q.Read();
        Assert.AreEqual(ChangedError(), GetLastErrorText(), 'Read after the save');
    end;

    [Test]
    procedure NoTrigger_ReadAfterSaveWithResultDropped()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Q.SaveAsCsv(Out);
        Assert.IsFalse(Q.Read(), 'Read after the save');
    end;

    [Test]
    procedure FilteringTrigger_ReadAfterSaveWithResultDropped()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Q.SaveAsCsv(Out);
        asserterror Q.Read();
        Assert.AreEqual(ChangedError(), GetLastErrorText(), 'Read after the save');
    end;

    [Test]
    procedure NoTrigger_StaticSaveLeavesTheOpenRows()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Plain";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Query.SaveAsCsv(Query::"VTQ Open Plain", Out), 'static save');
        Assert.IsTrue(Q.Read(), 'Read after the static save');
        Assert.AreEqual(2, Q.Id, 'the next row');
    end;

    [Test]
    procedure FilteringTrigger_StaticSaveLeavesTheOpenRows()
    var
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Open Filtering";
        Out: OutStream;
    begin
        Start();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        Assert.IsTrue(Q.Read(), 'read before the save');
        Assert.IsTrue(Query.SaveAsCsv(Query::"VTQ Open Filtering", Out), 'static save');
        Assert.IsTrue(Q.Read(), 'Read after the static save');
        Assert.AreEqual(3, Q.Id, 'the next row');
    end;
}
