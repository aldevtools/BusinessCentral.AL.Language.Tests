// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: QxeFixtures.al (table, permission set and queries 69966-69979); Permissions Mock (131006).
// What is pinned: which earlier use of a query in the session changes the answer of a later use under a permission set
// without Execute on the query. "With full permissions" means before the mock is started.

codeunit 69967 "QXE Query Execute Reuse"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Assert: Codeunit Assert;
        Mock: Codeunit "Permissions Mock";

    local procedure Initialize()
    var
        Row: Record "QXE Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    local procedure Restrict()
    begin
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('QXE Data Only');
        ClearLastError();
    end;

    local procedure Restore()
    begin
        Mock.ClearAssignments();
        Mock.Stop();
    end;

    local procedure Lines(var TempBlob: Codeunit "Temp Blob"): Integer
    var
        InStr: InStream;
        Line: Text;
        Count: Integer;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Count += 1;
        end;
        exit(Count);
    end;

    [Test]
    procedure Query_SaveAsCsv_TriggerQueryNotUsedBefore_AnswersFalseTwice()
    // CLAIM: Without Execute, SaveAsCsv of a query with OnBeforeOpen that was not used before writes the header line only, answers false and leaves DB:ExecuteObjDenied as the last error code; a second call does the same.
    var
        Q: Query "QXE Trigger Fresh";
        First: Codeunit "Temp Blob";
        Second: Codeunit "Temp Blob";
        FirstStream: OutStream;
        SecondStream: OutStream;
        FirstAnswer: Boolean;
        SecondAnswer: Boolean;
        FirstCode: Text;
        SecondCode: Text;
    begin
        Initialize();
        First.CreateOutStream(FirstStream);
        Second.CreateOutStream(SecondStream);
        Restrict();

        FirstAnswer := Q.SaveAsCsv(FirstStream);
        FirstCode := GetLastErrorCode();
        ClearLastError();
        SecondAnswer := Q.SaveAsCsv(SecondStream);
        SecondCode := GetLastErrorCode();

        Restore();
        Assert.IsFalse(FirstAnswer, 'first save');
        Assert.AreEqual('DB:ExecuteObjDenied', FirstCode, 'last error code of the first save');
        Assert.AreEqual(1, Lines(First), 'lines of the first file');
        Assert.IsFalse(SecondAnswer, 'second save');
        Assert.AreEqual('DB:ExecuteObjDenied', SecondCode, 'last error code of the second save');
        Assert.AreEqual(1, Lines(Second), 'lines of the second file');
    end;

    [Test]
    procedure Query_SaveAsCsv_PlainQueryNotUsedBefore_AnswersFalseTwice()
    // CLAIM: The same for a query without a trigger.
    var
        Q: Query "QXE Plain Fresh";
        First: Codeunit "Temp Blob";
        Second: Codeunit "Temp Blob";
        FirstStream: OutStream;
        SecondStream: OutStream;
        FirstAnswer: Boolean;
        SecondAnswer: Boolean;
        FirstCode: Text;
        SecondCode: Text;
    begin
        Initialize();
        First.CreateOutStream(FirstStream);
        Second.CreateOutStream(SecondStream);
        Restrict();

        FirstAnswer := Q.SaveAsCsv(FirstStream);
        FirstCode := GetLastErrorCode();
        ClearLastError();
        SecondAnswer := Q.SaveAsCsv(SecondStream);
        SecondCode := GetLastErrorCode();

        Restore();
        Assert.IsFalse(FirstAnswer, 'first save');
        Assert.AreEqual('DB:ExecuteObjDenied', FirstCode, 'last error code of the first save');
        Assert.AreEqual(1, Lines(First), 'lines of the first file');
        Assert.IsFalse(SecondAnswer, 'second save');
        Assert.AreEqual('DB:ExecuteObjDenied', SecondCode, 'last error code of the second save');
        Assert.AreEqual(1, Lines(Second), 'lines of the second file');
    end;

    [Test]
    procedure Query_SaveAsCsv_TriggerQueryOpenedBefore_WritesTheRows()
    // CLAIM: After Open and Close with full permissions through another variable, SaveAsCsv of a query with OnBeforeOpen answers true without Execute and writes the three rows.
    var
        Earlier: Query "QXE Trigger Opened Save";
        Q: Query "QXE Trigger Opened Save";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Answer: Boolean;
    begin
        Initialize();
        Earlier.Open();
        Earlier.Close();
        TempBlob.CreateOutStream(Out);
        Restrict();

        Answer := Q.SaveAsCsv(Out);

        Restore();
        Assert.IsTrue(Answer, 'save');
        Assert.AreEqual(4, Lines(TempBlob), 'header and three rows');
    end;

    [Test]
    procedure Query_SaveAsCsv_PlainQueryOpenedButNotRead_AnswersFalse()
    // CLAIM: After Open and Close with full permissions, without a Read, SaveAsCsv of a query without a trigger still answers false without Execute.
    var
        Earlier: Query "QXE Plain Opened Save";
        Q: Query "QXE Plain Opened Save";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Answer: Boolean;
        ErrorCode: Text;
    begin
        Initialize();
        Earlier.Open();
        Earlier.Close();
        TempBlob.CreateOutStream(Out);
        Restrict();

        Answer := Q.SaveAsCsv(Out);
        ErrorCode := GetLastErrorCode();

        Restore();
        Assert.IsFalse(Answer, 'save');
        Assert.AreEqual('DB:ExecuteObjDenied', ErrorCode, 'last error code of the save');
        Assert.AreEqual(1, Lines(TempBlob), 'header only');
    end;

    [Test]
    procedure Query_SaveAsCsv_PlainQueryReadBefore_WritesTheRows()
    // CLAIM: After Open, Read to the end and Close with full permissions, SaveAsCsv of a query without a trigger answers true without Execute and writes the three rows.
    var
        Earlier: Query "QXE Plain Read Save";
        Q: Query "QXE Plain Read Save";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Answer: Boolean;
    begin
        Initialize();
        Earlier.Open();
        while Earlier.Read() do;
        Earlier.Close();
        TempBlob.CreateOutStream(Out);
        Restrict();

        Answer := Q.SaveAsCsv(Out);

        Restore();
        Assert.IsTrue(Answer, 'save');
        Assert.AreEqual(4, Lines(TempBlob), 'header and three rows');
    end;

    [Test]
    procedure Query_Read_PlainQuerySavedBefore_ReturnsARow()
    // CLAIM: After SaveAsCsv with full permissions, Open and Read of a query without a trigger succeed without Execute and return the first row.
    var
        Earlier: Query "QXE Plain Saved Read";
        Q: Query "QXE Plain Saved Read";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        HasRow: Boolean;
        FirstId: Integer;
    begin
        Initialize();
        TempBlob.CreateOutStream(Out);
        Earlier.SaveAsCsv(Out);
        Restrict();

        Q.Open();
        HasRow := Q.Read();
        FirstId := Q.Id;
        Q.Close();

        Restore();
        Assert.IsTrue(HasRow, 'read');
        Assert.AreEqual(1, FirstId, 'id of the first row');
    end;

    [Test]
    procedure Query_Read_PlainQueryReadBefore_ReturnsARow()
    // CLAIM: After Open, Read to the end and Close with full permissions, Open and Read of a query without a trigger succeed without Execute and return the first row.
    var
        Earlier: Query "QXE Plain Read Read";
        Q: Query "QXE Plain Read Read";
        HasRow: Boolean;
        FirstId: Integer;
    begin
        Initialize();
        Earlier.Open();
        while Earlier.Read() do;
        Earlier.Close();
        Restrict();

        Q.Open();
        HasRow := Q.Read();
        FirstId := Q.Id;
        Q.Close();

        Restore();
        Assert.IsTrue(HasRow, 'read');
        Assert.AreEqual(1, FirstId, 'id of the first row');
    end;

    [Test]
    procedure Query_SaveAsCsv_PlainQuerySavedBefore_WritesTheRows()
    // CLAIM: After SaveAsCsv with full permissions, a second SaveAsCsv of a query without a trigger answers true without Execute and writes the three rows.
    var
        Earlier: Query "QXE Plain Saved Save";
        Q: Query "QXE Plain Saved Save";
        EarlierBlob: Codeunit "Temp Blob";
        TempBlob: Codeunit "Temp Blob";
        EarlierStream: OutStream;
        Out: OutStream;
        Answer: Boolean;
    begin
        Initialize();
        EarlierBlob.CreateOutStream(EarlierStream);
        Earlier.SaveAsCsv(EarlierStream);
        TempBlob.CreateOutStream(Out);
        Restrict();

        Answer := Q.SaveAsCsv(Out);

        Restore();
        Assert.IsTrue(Answer, 'save');
        Assert.AreEqual(4, Lines(TempBlob), 'header and three rows');
    end;

    [Test]
    procedure Query_Read_TriggerQueryOpenedBefore_ReturnsARow()
    // CLAIM: After Open and Close with full permissions, Open and Read of a query with OnBeforeOpen succeed without Execute and return the first row.
    var
        Earlier: Query "QXE Trigger Opened Read";
        Q: Query "QXE Trigger Opened Read";
        HasRow: Boolean;
        FirstId: Integer;
    begin
        Initialize();
        Earlier.Open();
        Earlier.Close();
        Restrict();

        Q.Open();
        HasRow := Q.Read();
        FirstId := Q.Id;
        Q.Close();

        Restore();
        Assert.IsTrue(HasRow, 'read');
        Assert.AreEqual(1, FirstId, 'id of the first row');
    end;

    [Test]
    procedure Query_SaveAsCsv_TriggerQueryOnlyFilteredBefore_AnswersFalse()
    // CLAIM: SetRange and TopNumberOfRows with full permissions, without Open, do not change the answer of a later SaveAsCsv without Execute.
    var
        Earlier: Query "QXE Trigger Filtered";
        Q: Query "QXE Trigger Filtered";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Answer: Boolean;
        ErrorCode: Text;
    begin
        Initialize();
        Earlier.SetRange(Id, 1, 2);
        Earlier.TopNumberOfRows(2);
        TempBlob.CreateOutStream(Out);
        Restrict();

        Answer := Q.SaveAsCsv(Out);
        ErrorCode := GetLastErrorCode();

        Restore();
        Assert.IsFalse(Answer, 'save');
        Assert.AreEqual('DB:ExecuteObjDenied', ErrorCode, 'last error code of the save');
        Assert.AreEqual(1, Lines(TempBlob), 'header only');
    end;

    [Test]
    procedure Query_Read_PlainQueryDeniedBefore_IsDeniedAgain()
    // CLAIM: Without Execute, a query without a trigger that was not used before opens and its Read raises DB:ExecuteObjDenied; a second Open and Read raise it again.
    var
        Q: Query "QXE Plain Denied Read";
    begin
        Initialize();
        Restrict();

        Q.Open();
        asserterror Q.Read();
        Assert.ExpectedErrorCode('DB:ExecuteObjDenied');
        Q.Close();
        ClearLastError();
        Q.Open();
        asserterror Q.Read();
        Assert.ExpectedErrorCode('DB:ExecuteObjDenied');

        Restore();
    end;

    [Test]
    procedure Query_SaveAsCsv_OtherQueryObjectUsedBefore_AnswersFalse()
    // CLAIM: Using one query with full permissions does not change the answer for another query object over the same table with the same columns and trigger.
    var
        UsedTwin: Query "QXE Trigger Used Twin";
        UsedAgain: Query "QXE Trigger Used Twin";
        Unused: Query "QXE Trigger Unused Twin";
        UsedBlob: Codeunit "Temp Blob";
        UnusedBlob: Codeunit "Temp Blob";
        UsedStream: OutStream;
        UnusedStream: OutStream;
        UsedAnswer: Boolean;
        UnusedAnswer: Boolean;
        UnusedCode: Text;
    begin
        Initialize();
        UsedTwin.Open();
        UsedTwin.Close();
        UsedBlob.CreateOutStream(UsedStream);
        UnusedBlob.CreateOutStream(UnusedStream);
        Restrict();

        UsedAnswer := UsedAgain.SaveAsCsv(UsedStream);
        ClearLastError();
        UnusedAnswer := Unused.SaveAsCsv(UnusedStream);
        UnusedCode := GetLastErrorCode();

        Restore();
        Assert.IsTrue(UsedAnswer, 'save of the used query');
        Assert.IsFalse(UnusedAnswer, 'save of the other query');
        Assert.AreEqual('DB:ExecuteObjDenied', UnusedCode, 'last error code of the other query');
    end;

    [Test]
    procedure Query_SaveAsCsv_ResultNotUsed_RaisesExecuteDeniedAfterTheHeader()
    // CLAIM: Without Execute, SaveAsCsv of a query not used before whose return value is not used raises DB:ExecuteObjDenied, and the stream holds the header line.
    var
        Q: Query "QXE Plain Unused Result";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Initialize();
        TempBlob.CreateOutStream(Out);
        Restrict();

        asserterror Q.SaveAsCsv(Out);
        Assert.ExpectedErrorCode('DB:ExecuteObjDenied');

        Restore();
        Assert.AreEqual(1, Lines(TempBlob), 'header only');
    end;
}
