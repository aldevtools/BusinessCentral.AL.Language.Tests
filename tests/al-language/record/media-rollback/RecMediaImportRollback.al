// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-instream-text-text-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// ImportStream belongs to the transaction: an error that rolls back removes the media imported since the last Commit,
// whether or not the row was written. The record variable keeps the media id.
// BC versions: 27.5+

// local object: the test commits and counts the media of rows no other test writes.
table 68941 "REC MRB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Content; Media) { }
        field(3; Pictures; MediaSet) { }
        field(4; FailInsert; Boolean) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        if FailInsert then
            Error('insert refused');
    end;
}

// local object: a Codeunit.Run that imports, writes and fails.
codeunit 68942 "REC MRB Failing Run"
{
    TableNo = "REC MRB Row";

    var
        ImportedId: Guid;

    trigger OnRun()
    var
        Content: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
    begin
        Content.CreateOutStream(OutStr);
        OutStr.WriteText('from run');
        Content.CreateInStream(InStr);
        ImportedId := Rec.Content.ImportStream(InStr, 'run.txt');
        Rec.Modify();
        Error('run failed');
    end;

    procedure GetImportedId(): Guid
    begin
        exit(ImportedId);
    end;
}

codeunit 68943 "REC MRB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ImportStream_RowNotWrittenThenError_RemovesTheMedia()
    // CLAIM: an import followed by an error removes the imported media although no row was written, and keeps the committed one.
    var
        Row: Record "REC MRB Row";
        FirstId: Guid;
        SecondId: Guid;
    begin
        Initialize();
        FirstId := SeedRow(Row);
        SecondId := Import(Row, 'second');
        Assert.AreEqual('there', Presence(SecondId), 'control: imported media before the error');

        asserterror Error('rollback');
        Assert.ExpectedError('rollback');

        Assert.AreEqual('there,gone', Presence(FirstId) + ',' + Presence(SecondId), 'committed and imported media');
    end;

    [Test]
    procedure ImportStream_ModifyThenError_RemovesTheMedia()
    // CLAIM: after a successful Modify, a later error removes the imported media and the stored row has the committed one again.
    var
        Row: Record "REC MRB Row";
        Stored: Record "REC MRB Row";
        FirstId: Guid;
        SecondId: Guid;
    begin
        Initialize();
        FirstId := SeedRow(Row);
        SecondId := Import(Row, 'second');
        Row.Modify();

        asserterror Error('rollback');
        Assert.ExpectedError('rollback');

        Stored.Get(1);
        Assert.AreEqual('there,gone', Presence(FirstId) + ',' + Presence(SecondId), 'committed and imported media');
        Assert.AreEqual(FirstId, Stored.Content.MediaId(), 'media of the stored row');
    end;

    [Test]
    procedure ImportStream_InsertTriggerError_RemovesTheMedia()
    // CLAIM: an Insert whose trigger raises an error removes the media imported for the new row.
    var
        Row: Record "REC MRB Row";
        SecondId: Guid;
    begin
        Initialize();
        Row."No." := 2;
        Row.FailInsert := true;
        SecondId := Import(Row, 'second');
        Assert.AreEqual('there', Presence(SecondId), 'control: imported media before the Insert');

        asserterror Row.Insert(true);
        Assert.ExpectedError('insert refused');

        Assert.AreEqual('gone', Presence(SecondId), 'imported media');
    end;

    [Test]
    procedure ImportStream_InsertThenError_RemovesTheMedia()
    // CLAIM: after a successful Insert, a later error removes the media and the row.
    var
        Row: Record "REC MRB Row";
        SecondId: Guid;
    begin
        Initialize();
        Row."No." := 2;
        SecondId := Import(Row, 'second');
        Row.Insert(true);
        Assert.AreEqual('there', Presence(SecondId), 'control: imported media before the error');

        asserterror Error('rollback');
        Assert.ExpectedError('rollback');

        Assert.AreEqual('gone', Presence(SecondId), 'imported media');
        Assert.IsFalse(Row.Get(2), 'row after the rollback');
    end;

    [Test]
    procedure ImportStream_InFailedCodeunitRun_RemovesTheMedia()
    // CLAIM: media imported inside a Codeunit.Run that returns false is removed, the committed media stays.
    var
        Row: Record "REC MRB Row";
        FailingRun: Codeunit "REC MRB Failing Run";
        FirstId: Guid;
        Ok: Boolean;
    begin
        Initialize();
        FirstId := SeedRow(Row);

        Ok := FailingRun.Run(Row);

        Assert.IsFalse(Ok, 'result of Run');
        Assert.AreEqual('run failed', GetLastErrorText(), 'error of the run');
        Assert.IsFalse(IsNullGuid(FailingRun.GetImportedId()), 'control: the run imported a media');
        Assert.AreEqual('there,gone', Presence(FirstId) + ',' + Presence(FailingRun.GetImportedId()), 'committed and imported media');
    end;

    [Test]
    procedure ImportStream_CommittedThenError_KeepsTheMedia()
    // CLAIM: media imported before a Commit stays when a later error rolls back, one imported after it is removed.
    var
        Row: Record "REC MRB Row";
        SecondId: Guid;
        ThirdId: Guid;
    begin
        Initialize();
        SeedRow(Row);
        SecondId := Import(Row, 'second');
        Commit();
        ThirdId := Import(Row, 'third');
        Assert.AreEqual('there', Presence(ThirdId), 'control: third media before the error');

        asserterror Error('rollback');
        Assert.ExpectedError('rollback');

        Assert.AreEqual('there,gone', Presence(SecondId) + ',' + Presence(ThirdId), 'second and third media');
    end;

    [Test]
    procedure ImportStream_RolledBack_VariableKeepsTheMediaId()
    // CLAIM: after the rollback the record variable still returns the id of the removed media, and HasValue is false.
    var
        Row: Record "REC MRB Row";
        SecondId: Guid;
    begin
        Initialize();
        SeedRow(Row);
        SecondId := Import(Row, 'second');
        Assert.IsTrue(Row.Content.HasValue(), 'control: HasValue before the error');

        asserterror Error('rollback');
        Assert.ExpectedError('rollback');

        Assert.AreEqual(SecondId, Row.Content.MediaId(), 'media id of the variable');
        Assert.IsFalse(Row.Content.HasValue(), 'HasValue of the variable');
    end;

    [Test]
    procedure MediaSetImportStream_ThenError_RemovesMediaAndSetEntry()
    // CLAIM: a media imported into a MediaSet is removed by the rollback and the set no longer counts it.
    var
        Row: Record "REC MRB Row";
        Content: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        MediaId: Guid;
    begin
        Initialize();
        SeedRow(Row);
        Content.CreateOutStream(OutStr);
        OutStr.WriteText('in set');
        Content.CreateInStream(InStr);
        Row.Pictures.ImportStream(InStr, 'set.txt');
        MediaId := Row.Pictures.Item(1);
        Assert.AreEqual('there 1', Presence(MediaId) + ' ' + Format(Row.Pictures.Count(), 0, 9), 'control: set before the error');

        asserterror Error('rollback');
        Assert.ExpectedError('rollback');

        Assert.AreEqual('gone 0', Presence(MediaId) + ' ' + Format(Row.Pictures.Count(), 0, 9), 'set after the error');
    end;

    local procedure Initialize()
    var
        Row: Record "REC MRB Row";
    begin
        Row.DeleteAll();
        Commit();
        ClearLastError();
    end;

    // A committed row 1 with one media.
    local procedure SeedRow(var Row: Record "REC MRB Row") MediaId: Guid
    begin
        Row."No." := 1;
        MediaId := Import(Row, 'first');
        Row.Insert();
        Commit();
    end;

    local procedure Import(var Row: Record "REC MRB Row"; Value: Text): Guid
    var
        Content: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
    begin
        Content.CreateOutStream(OutStr);
        OutStr.WriteText(Value);
        Content.CreateInStream(InStr);
        exit(Row.Content.ImportStream(InStr, Value + '.txt'));
    end;

    local procedure Presence(MediaId: Guid): Text
    var
        TenantMedia: Record "Tenant Media";
    begin
        if IsNullGuid(MediaId) then
            exit('null');
        if TenantMedia.Get(MediaId) then
            exit('there');
        exit('gone');
    end;
}
