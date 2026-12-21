// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpagetestpage-runpagebackgroundtask-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-get-method
// Scope: in-scope
// local object: what a page background task's worker's Get, FindFirst and IsEmpty answer for a row the test session inserts
//   into Tenant Media, into Tenant Media Set and into an own table with a Blob field, with and without a Commit
// Fixtures used: shared Assert (60021); own table 97001, page 97002, worker codeunit 97003, test codeunit 97004
// Probe (al-runner, corpus case BgTaskCalcCache.al BgCalcCache_TenantMediaGet_DoesNotSeeTheInsert): that case answers 'No / No'
//   and fits two rules: the worker's read cache also covers Tenant Media, or the worker never sees the test session's uncommitted
//   Tenant Media insert. Each cell opens page 97002 and runs the worker twice with TestPage.RunPageBackgroundTask on a new Guid
//   key K: 'first / again'. Positions: the test session inserts K, then the worker reads K twice (InsertFirst); the worker reads
//   K, the test session inserts K, the worker reads K (SameKeyReadFirst); the worker reads another key, the test session inserts
//   K, the worker reads K (OtherKeyReadFirst). The insert is Insert(false), followed by a Commit (Committed) or not
//   (Uncommitted), and by a Get of the row in the test session unless the name says NoTestRead.
// Facts (the same in all three tables, Get, FindFirst and IsEmpty alike):
//   - The worker sees the test session's uncommitted insert of a key it did not read before (InsertFirst, OtherKeyReadFirst).
//   - After the worker read key K and found nothing, an uncommitted insert of K stays unseen by its next read of K
//     (SameKeyReadFirst: 'No / No', 'empty Yes / empty Yes'); a Commit after the insert makes the next read see it.
//   So the worker's read cache covers Tenant Media like any table; the worker is not blind to uncommitted Tenant Media rows.
//   The test session's own read after the insert does not change any answer.
// Not measured: Insert(true), Modify and Delete of a row the worker read, a row found first and changed later, other Tenant
//   Media sources (Media.ImportStream, MediaSet), a read of the same key by another read method between the two reads, CalcFields
//   over Tenant Media (BgTaskCalcCache.al), other system tables.
// BC versions: 27.5, 28.5, 29.0 (local BC on Linux containers with the CI setup, the same answers on all three).

table 97001 "BgTask Media Read Row"
{
    DataClassification = SystemMetadata;
    ReplicateData = false;

    fields
    {
        field(1; ID; Guid) { }
        field(2; Description; Text[250]) { }
        field(3; Content; Blob) { }
    }

    keys
    {
        key(PK; ID) { Clustered = true; }
    }
}

page 97002 "BgTask Media Read Rows"
{
    PageType = List;
    SourceTable = "BgTask Media Read Row";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ID; Rec.ID) { }
            }
        }
    }
}

codeunit 97003 "BgTask Media Read Worker"
{
    trigger OnRun()
    var
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
        K: Guid;
    begin
        Parameters := Page.GetBackgroundParameters();
        Evaluate(K, Parameters.Get('Key'));
        Results.Add('Seen', Read(Parameters.Get('Table'), Parameters.Get('Op'), K));
        Page.SetBackgroundTaskResult(Results);
    end;

    procedure Read(Tab: Text; Op: Text; K: Guid): Text
    var
        TenantMedia: Record "Tenant Media";
        MediaSet: Record "Tenant Media Set";
        Row: Record "BgTask Media Read Row";
    begin
        case Tab + ':' + Op of
            'tm:get':
                exit(Format(TenantMedia.Get(K)));
            'tm:first':
                begin
                    TenantMedia.SetRange(ID, K);
                    exit(Format(TenantMedia.FindFirst()));
                end;
            'tm:empty':
                begin
                    TenantMedia.SetRange(ID, K);
                    exit('empty ' + Format(TenantMedia.IsEmpty()));
                end;
            'reg:get':
                exit(Format(Row.Get(K)));
            'reg:first':
                begin
                    Row.SetRange(ID, K);
                    exit(Format(Row.FindFirst()));
                end;
            'reg:empty':
                begin
                    Row.SetRange(ID, K);
                    exit('empty ' + Format(Row.IsEmpty()));
                end;
            'tms:get':
                exit(Format(MediaSet.Get(K)));
            'tms:first':
                begin
                    MediaSet.SetRange(ID, K);
                    exit(Format(MediaSet.FindFirst()));
                end;
            'tms:empty':
                begin
                    MediaSet.SetRange(ID, K);
                    exit('empty ' + Format(MediaSet.IsEmpty()));
                end;
        end;
        Error('Read %1 %2', Tab, Op);
    end;
}

codeunit 97004 "BgTask Media Read Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Run(var Rows: TestPage "BgTask Media Read Rows"; Tab: Text; Op: Text; K: Guid): Text
    var
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
        Seen: Text;
    begin
        Parameters.Add('Table', Tab);
        Parameters.Add('Op', Op);
        Parameters.Add('Key', Format(K));
        Results := Rows.RunPageBackgroundTask(Codeunit::"BgTask Media Read Worker", Parameters, false);
        Results.Get('Seen', Seen);
        exit(Seen);
    end;

    // Inserts the row of key K into the table; TestRead: the test session then reads the row (so no insert is held back).
    local procedure Add(Tab: Text; K: Guid; TestRead: Boolean)
    var
        TenantMedia: Record "Tenant Media";
        MediaSet: Record "Tenant Media Set";
        Row: Record "BgTask Media Read Row";
    begin
        case Tab of
            'tm':
                begin
                    TenantMedia.ID := K;
                    TenantMedia.Description := 'm';
                    TenantMedia.Insert(false);
                    if TestRead then
                        TenantMedia.Get(K);
                end;
            'reg':
                begin
                    Row.ID := K;
                    Row.Description := 'm';
                    Row.Insert(false);
                    if TestRead then
                        Row.Get(K);
                end;
            'tms':
                begin
                    MediaSet.ID := K;
                    MediaSet.Insert(false);
                    if TestRead then begin
                        MediaSet.SetRange(ID, K);
                        MediaSet.FindFirst();
                    end;
                end;
        end;
    end;

    local procedure Remove(Tab: Text; K: Guid)
    var
        TenantMedia: Record "Tenant Media";
        MediaSet: Record "Tenant Media Set";
        Row: Record "BgTask Media Read Row";
    begin
        case Tab of
            'tm':
                begin
                    TenantMedia.SetRange(ID, K);
                    TenantMedia.DeleteAll();
                end;
            'reg':
                begin
                    Row.SetRange(ID, K);
                    Row.DeleteAll();
                end;
            'tms':
                begin
                    MediaSet.SetRange(ID, K);
                    MediaSet.DeleteAll();
                end;
        end;
        Commit();
    end;

    // Position 'before': insert, then the worker reads K twice. 'after': the worker reads K, insert, the worker reads K.
    // 'other': the worker reads another key, insert, the worker reads K. Commit 'c': a Commit after the insert. 'first / again'.
    local procedure Cell(Tab: Text; CommitMode: Text; Pos: Text; Op: Text; TestRead: Boolean): Text
    var
        Rows: TestPage "BgTask Media Read Rows";
        K: Guid;
        Other: Guid;
        Seen: Text;
    begin
        K := CreateGuid();
        Other := CreateGuid();
        Commit();
        Rows.OpenView();
        case Pos of
            'before':
                begin
                    Add(Tab, K, TestRead);
                    if CommitMode = 'c' then
                        Commit();
                    Seen := Run(Rows, Tab, Op, K);
                end;
            'after':
                begin
                    Seen := Run(Rows, Tab, Op, K);
                    Add(Tab, K, TestRead);
                    if CommitMode = 'c' then
                        Commit();
                end;
            'other':
                begin
                    Seen := Run(Rows, Tab, Op, Other);
                    Add(Tab, K, TestRead);
                    if CommitMode = 'c' then
                        Commit();
                end;
        end;
        Seen += ' / ' + Run(Rows, Tab, Op, K);
        Rows.Close();
        Remove(Tab, K);
        exit(Seen);
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_CommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tm', 'c', 'before', 'get', true), 'Tenant Media, Get, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_CommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tm', 'c', 'before', 'first', true), 'Tenant Media, FindFirst, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_CommittedInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('tm', 'c', 'before', 'empty', true), 'Tenant Media, IsEmpty, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'c', 'after', 'get', true), 'Tenant Media, Get, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'c', 'after', 'first', true), 'Tenant Media, FindFirst, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('tm', 'c', 'after', 'empty', true), 'Tenant Media, IsEmpty, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'c', 'other', 'get', true), 'Tenant Media, Get, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'c', 'other', 'first', true), 'Tenant Media, FindFirst, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('tm', 'c', 'other', 'empty', true), 'Tenant Media, IsEmpty, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_UncommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tm', 'u', 'before', 'get', true), 'Tenant Media, Get, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_UncommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tm', 'u', 'before', 'first', true), 'Tenant Media, FindFirst, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_UncommittedInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('tm', 'u', 'before', 'empty', true), 'Tenant Media, IsEmpty, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('tm', 'u', 'after', 'get', true), 'Tenant Media, Get, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('tm', 'u', 'after', 'first', true), 'Tenant Media, FindFirst, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty Yes', Cell('tm', 'u', 'after', 'empty', true), 'Tenant Media, IsEmpty, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'u', 'other', 'get', true), 'Tenant Media, Get, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'u', 'other', 'first', true), 'Tenant Media, FindFirst, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('tm', 'u', 'other', 'empty', true), 'Tenant Media, IsEmpty, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_CommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('reg', 'c', 'before', 'get', true), 'own table with a Blob, Get, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_CommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('reg', 'c', 'before', 'first', true), 'own table with a Blob, FindFirst, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_CommittedInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('reg', 'c', 'before', 'empty', true), 'own table with a Blob, IsEmpty, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'c', 'after', 'get', true), 'own table with a Blob, Get, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'c', 'after', 'first', true), 'own table with a Blob, FindFirst, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('reg', 'c', 'after', 'empty', true), 'own table with a Blob, IsEmpty, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'c', 'other', 'get', true), 'own table with a Blob, Get, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'c', 'other', 'first', true), 'own table with a Blob, FindFirst, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('reg', 'c', 'other', 'empty', true), 'own table with a Blob, IsEmpty, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_UncommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('reg', 'u', 'before', 'get', true), 'own table with a Blob, Get, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_UncommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('reg', 'u', 'before', 'first', true), 'own table with a Blob, FindFirst, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_UncommittedInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('reg', 'u', 'before', 'empty', true), 'own table with a Blob, IsEmpty, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('reg', 'u', 'after', 'get', true), 'own table with a Blob, Get, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('reg', 'u', 'after', 'first', true), 'own table with a Blob, FindFirst, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty Yes', Cell('reg', 'u', 'after', 'empty', true), 'own table with a Blob, IsEmpty, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'u', 'other', 'get', true), 'own table with a Blob, Get, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'u', 'other', 'first', true), 'own table with a Blob, FindFirst, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('reg', 'u', 'other', 'empty', true), 'own table with a Blob, IsEmpty, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_Get_CommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tms', 'c', 'before', 'get', true), 'Tenant Media Set, Get, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_FindFirst_CommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tms', 'c', 'before', 'first', true), 'Tenant Media Set, FindFirst, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_IsEmpty_CommittedInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('tms', 'c', 'before', 'empty', true), 'Tenant Media Set, IsEmpty, committed, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_Get_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tms', 'c', 'after', 'get', true), 'Tenant Media Set, Get, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_FindFirst_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tms', 'c', 'after', 'first', true), 'Tenant Media Set, FindFirst, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_IsEmpty_CommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('tms', 'c', 'after', 'empty', true), 'Tenant Media Set, IsEmpty, committed, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_Get_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tms', 'c', 'other', 'get', true), 'Tenant Media Set, Get, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_FindFirst_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tms', 'c', 'other', 'first', true), 'Tenant Media Set, FindFirst, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_IsEmpty_CommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('tms', 'c', 'other', 'empty', true), 'Tenant Media Set, IsEmpty, committed, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_Get_UncommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tms', 'u', 'before', 'get', true), 'Tenant Media Set, Get, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_FindFirst_UncommittedInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tms', 'u', 'before', 'first', true), 'Tenant Media Set, FindFirst, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_IsEmpty_UncommittedInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('tms', 'u', 'before', 'empty', true), 'Tenant Media Set, IsEmpty, uncommitted, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_Get_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('tms', 'u', 'after', 'get', true), 'Tenant Media Set, Get, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_FindFirst_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('tms', 'u', 'after', 'first', true), 'Tenant Media Set, FindFirst, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_IsEmpty_UncommittedSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty Yes', Cell('tms', 'u', 'after', 'empty', true), 'Tenant Media Set, IsEmpty, uncommitted, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_Get_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tms', 'u', 'other', 'get', true), 'Tenant Media Set, Get, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_FindFirst_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tms', 'u', 'other', 'first', true), 'Tenant Media Set, FindFirst, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMediaSet_IsEmpty_UncommittedOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('tms', 'u', 'other', 'empty', true), 'Tenant Media Set, IsEmpty, uncommitted, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_UncommittedNoTestReadInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tm', 'u', 'before', 'get', false), 'Tenant Media, Get, uncommitted without a test read, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_UncommittedNoTestReadInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('tm', 'u', 'before', 'first', false), 'Tenant Media, FindFirst, uncommitted without a test read, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_UncommittedNoTestReadInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('tm', 'u', 'before', 'empty', false), 'Tenant Media, IsEmpty, uncommitted without a test read, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_UncommittedNoTestReadSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('tm', 'u', 'after', 'get', false), 'Tenant Media, Get, uncommitted without a test read, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_UncommittedNoTestReadSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('tm', 'u', 'after', 'first', false), 'Tenant Media, FindFirst, uncommitted without a test read, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_UncommittedNoTestReadSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty Yes', Cell('tm', 'u', 'after', 'empty', false), 'Tenant Media, IsEmpty, uncommitted without a test read, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_Get_UncommittedNoTestReadOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'u', 'other', 'get', false), 'Tenant Media, Get, uncommitted without a test read, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_FindFirst_UncommittedNoTestReadOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('tm', 'u', 'other', 'first', false), 'Tenant Media, FindFirst, uncommitted without a test read, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_TenantMedia_IsEmpty_UncommittedNoTestReadOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('tm', 'u', 'other', 'empty', false), 'Tenant Media, IsEmpty, uncommitted without a test read, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_UncommittedNoTestReadInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('reg', 'u', 'before', 'get', false), 'own table with a Blob, Get, uncommitted without a test read, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_UncommittedNoTestReadInsertFirst()
    begin
        Assert.AreEqual('Yes / Yes', Cell('reg', 'u', 'before', 'first', false), 'own table with a Blob, FindFirst, uncommitted without a test read, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_UncommittedNoTestReadInsertFirst()
    begin
        Assert.AreEqual('empty No / empty No', Cell('reg', 'u', 'before', 'empty', false), 'own table with a Blob, IsEmpty, uncommitted without a test read, InsertBeforeFirstRead');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_UncommittedNoTestReadSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('reg', 'u', 'after', 'get', false), 'own table with a Blob, Get, uncommitted without a test read, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_UncommittedNoTestReadSameKeyReadFirst()
    begin
        Assert.AreEqual('No / No', Cell('reg', 'u', 'after', 'first', false), 'own table with a Blob, FindFirst, uncommitted without a test read, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_UncommittedNoTestReadSameKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty Yes', Cell('reg', 'u', 'after', 'empty', false), 'own table with a Blob, IsEmpty, uncommitted without a test read, InsertAfterReadOfSameKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_Get_UncommittedNoTestReadOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'u', 'other', 'get', false), 'own table with a Blob, Get, uncommitted without a test read, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_FindFirst_UncommittedNoTestReadOtherKeyReadFirst()
    begin
        Assert.AreEqual('No / Yes', Cell('reg', 'u', 'other', 'first', false), 'own table with a Blob, FindFirst, uncommitted without a test read, InsertAfterReadOfOtherKey');
    end;

    [Test]
    procedure BgTaskMediaRead_OwnBlobTable_IsEmpty_UncommittedNoTestReadOtherKeyReadFirst()
    begin
        Assert.AreEqual('empty Yes / empty No', Cell('reg', 'u', 'other', 'empty', false), 'own table with a Blob, IsEmpty, uncommitted without a test read, InsertAfterReadOfOtherKey');
    end;

}
