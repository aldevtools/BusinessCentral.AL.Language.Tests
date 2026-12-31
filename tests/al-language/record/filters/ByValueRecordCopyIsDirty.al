// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// BC versions: 29
// local object: each object is under test
// Fixtures used: none; page 79397 and codeunits 79402 to 79407; table, table extension and interface of
// ByValueRecordCopyChangedAgain.al
// What this measures: Record.IsDirty (BC 29 and later) of a by-value copy that fetched its row again, after Modify, Insert, Rename,
// a read, LoadFields, TransferFields, an assignment and Clear. Each act runs for the five callees and the three callers of
// ByValueRecordCopyChangedAgain.al, through a page, subscribers and a SingleInstance log of this file. The answer is the same every
// time.

#if BC29PLUS
codeunit 79404 "BVLA Dirty Log"
{
    SingleInstance = true;

    var
        Act: Text;
        Answer: Text;
        Trail: Text;
        UsedBy: Integer;
        Turn: Integer;

    procedure Start(NewAct: Text; NewUsedBy: Integer)
    begin
        Act := NewAct;
        UsedBy := NewUsedBy;
        Turn := 0;
        Trail := '';
        Answer := '';
    end;

    procedure SetAnswer(NewAnswer: Text)
    begin
        Answer := NewAnswer;
    end;

    procedure Result(): Text
    begin
        exit(Answer);
    end;

    /// The subscriber with the number UsedBy uses its copy. One before it reads a field of the record the event was raised with.
    procedure Subscriber(var Given: Record "BVLA Row"; var Got: Record "BVLA Row")
    begin
        Turn += 1;
        if Turn = UsedBy then
            Use(Got)
        else
            if Turn < UsedBy then
                if Given.Qty = 0 then;
    end;

    procedure Use(var Got: Record "BVLA Row")
    var
        Dirty: Codeunit "BVLA Dirty";
    begin
        Dirty.Use(Act, Got);
    end;
}

codeunit 79405 "BVLA Dirty Taker" implements "BVLA Take"
{
    var
        Log: Codeunit "BVLA Dirty Log";

    procedure Take(Got: Record "BVLA Row")
    begin
        Log.Use(Got);
    end;
}

page 79397 "BVLA Dirty Page"
{
    SourceTable = "BVLA Row";

    var
        Log: Codeunit "BVLA Dirty Log";

    procedure Take(Got: Record "BVLA Row")
    begin
        Log.Use(Got);
    end;

    procedure Raise(var Given: Record "BVLA Row")
    begin
        OnRaise(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaise(var Given: Record "BVLA Row"; Got: Record "BVLA Row")
    begin
    end;
}

codeunit 79406 "BVLA Dirty Subscribers"
{
    var
        Log: Codeunit "BVLA Dirty Log";

    [EventSubscriber(ObjectType::Page, Page::"BVLA Dirty Page", 'OnRaise', '', false, false)]
    local procedure SubOne(var Given: Record "BVLA Row"; Got: Record "BVLA Row")
    begin
        Log.Subscriber(Given, Got);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVLA Dirty Page", 'OnRaise', '', false, false)]
    local procedure SubTwo(var Given: Record "BVLA Row"; Got: Record "BVLA Row")
    begin
        Log.Subscriber(Given, Got);
    end;
}

codeunit 79407 "BVLA Dirty Caller"
{
    var
        Log: Codeunit "BVLA Dirty Log";

    /// The answers of the three callers (every field loaded, SetLoadFields only, SetLoadFields and Get), with a bar after each.
    procedure Answers(Act: Text; Callee: Text) All: Text
    begin
        All += One(Act, Callee, 'None') + '|';
        All += One(Act, Callee, 'Pending') + '|';
        All += One(Act, Callee, 'Load') + '|';
    end;

    local procedure One(Act: Text; Callee: Text; Load: Text): Text
    var
        Row: Record "BVLA Row";
        Taker: Codeunit "BVLA Dirty Taker";
        Face: Interface "BVLA Take";
        Pag: Page "BVLA Dirty Page";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Clear(Row);
        SelectLatestVersion();
        if Callee = 'EventSecond' then
            Log.Start(Act, 2)
        else
            Log.Start(Act, 1);
        if Load <> 'None' then
            Row.SetLoadFields(Txt);
        if Load <> 'Pending' then
            Row.Get(1);
        case Callee of
            'Codeunit':
                Taker.Take(Row);
            'Interface':
                begin
                    Face := Taker;
                    Face.Take(Row);
                end;
            'Page':
                Pag.Take(Row);
            'EventFirst', 'EventSecond':
                Pag.Raise(Row);
        end;
        exit(Log.Result());
    end;
}

codeunit 79402 "BVLA Dirty"
{
    procedure Use(Act: Text; var Got: Record "BVLA Row")
    var
        Other: Record "BVLA Row";
        Log: Codeunit "BVLA Dirty Log";
        Ref: RecordRef;
        Answer: Text;
    begin
        case Act of
            'ModifyDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Answer := Format(Got.IsDirty());
                end;
            'ModifySameDirty':
                begin
                    Got.Get(1);
                    Got.Modify();
                    Answer := Format(Got.IsDirty());
                end;
            'ModifyTrueDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify(true);
                    Answer := Format(Got.IsDirty());
                end;
            'ModifyGoneDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Other.Get(1);
                    Other.Delete();
                    Answer := Format(Got.Modify());
                    Answer += Format(Got.IsDirty());
                end;
            'ReadDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 0;
                    if Got.Note = 0 then;
                    Answer := Format(Got.IsDirty());
                end;
            'ValidateModifyDirty':
                begin
                    Got.Get(1);
                    Got.Validate(Qty, 5);
                    Got.Modify();
                    Answer := Format(Got.IsDirty());
                end;
            'InsertDirty':
                begin
                    Got.Get(1);
                    Got.Id := 2;
                    Got.Qty := 5;
                    Got.Insert();
                    Answer := Format(Got.IsDirty());
                end;
            'RenameDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 0;
                    Got.Rename(2);
                    Answer := Format(Got.IsDirty());
                end;
            'InitModifyDirty':
                begin
                    Got.Get(1);
                    Got.Init();
                    Got.Qty := 5;
                    Got.Modify();
                    Answer := Format(Got.IsDirty());
                end;
            'ResetModifyDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Reset();
                    Got.Modify();
                    Answer := Format(Got.IsDirty());
                end;
            'SetLoadModifyDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.SetLoadFields(Note);
                    Got.Modify();
                    Answer := Format(Got.IsDirty());
                end;
            'LoadDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 0;
                    Answer := Format(Got.LoadFields(Note));
                    Answer += Format(Got.IsDirty());
                end;
            'TransferDirty':
                begin
                    Got.Get(1);
                    Other.Get(1);
                    Got.Qty := 0;
                    Got.TransferFields(Other);
                    Answer := Format(Got.IsDirty());
                end;
            'ModifyAssignDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Other := Got;
                    Answer := Format(Other.IsDirty());
                end;
            'ModifyCopyDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Other.Copy(Got);
                    Answer := Format(Other.IsDirty());
                end;
            'ModifyRefDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Ref.GetTable(Got);
                    Answer := Format(Ref.IsDirty());
                end;
            'ModifyGetDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Got.Get(1);
                    Answer := Format(Got.IsDirty());
                end;
            'ModifyFindDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Got.FindFirst();
                    Answer := Format(Got.IsDirty());
                end;
            'ReadChangedDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    if Got.Note = 0 then;
                    Answer := Format(Got.IsDirty());
                end;
            'ReadSameDirty':
                begin
                    Got.Get(1);
                    if Got.Note = 0 then;
                    Answer := Format(Got.IsDirty());
                end;
            'ReadGetDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 0;
                    if Got.Note = 0 then;
                    Got.Get(1);
                    Answer := Format(Got.IsDirty());
                end;
            'ReadCopyDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 0;
                    if Got.Note = 0 then;
                    Other.Copy(Got);
                    Answer := Format(Other.IsDirty());
                end;
            'ModifyTwice':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Got.Qty := 6;
                    Answer := Format(Got.Modify());
                    Answer += Format(Got.IsDirty());
                end;
            'ModifyThenAssign':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Got.Note := 0;
                    Answer := Format(Got.IsDirty());
                end;
            'InsertAssignDirty':
                begin
                    Got.Get(1);
                    Got.Id := 2;
                    Got.Qty := 0;
                    Got.Insert();
                    Answer := Format(Got.IsDirty());
                end;
            'ModifyTransfer':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Other.Id := 7;
                    Other.Note := 3;
                    Got.TransferFields(Other);
                    Answer := Format(Got.IsDirty());
                end;
            'ModifySetTable':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Ref.GetTable(Got);
                    Ref.SetTable(Other);
                    Answer := Format(Other.IsDirty());
                end;
            'ModifyInsert':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Got.Id := 2;
                    Got.Insert();
                    Answer := Format(Got.IsDirty());
                end;
            'GetClearDirty':
                begin
                    Got.Get(1);
                    Clear(Got);
                    Answer := Format(Got.IsDirty());
                end;
            'ModifyClearDirty':
                begin
                    Got.Get(1);
                    Got.Qty := 5;
                    Got.Modify();
                    Clear(Got);
                    Answer := Format(Got.IsDirty());
                end;
            'FindDirty':
                begin
                    Got.Get(1);
                    Got.FindFirst();
                    Answer := Format(Got.IsDirty());
                end;
            'FindOnlyDirty':
                begin
                    Got.FindFirst();
                    Answer := Format(Got.IsDirty());
                end;
            'FindSetDirty':
                begin
                    Got.FindSet();
                    Answer := Format(Got.IsDirty());
                end;
        end;
        Log.SetAnswer(Answer);
    end;
}

codeunit 79403 "BVLA Dirty Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Caller: Codeunit "BVLA Dirty Caller";
        Assert: Codeunit Assert;

    [Test]
    procedure ModifyDirty()
    begin
        Check('ModifyDirty', 'No');
    end;

    [Test]
    procedure ModifySameDirty()
    begin
        Check('ModifySameDirty', 'No');
    end;

    [Test]
    procedure ModifyTrueDirty()
    begin
        Check('ModifyTrueDirty', 'No');
    end;

    [Test]
    procedure ModifyGoneDirty()
    begin
        Check('ModifyGoneDirty', 'NoYes');
    end;

    [Test]
    procedure ReadDirty()
    begin
        Check('ReadDirty', 'No');
    end;

    [Test]
    procedure ValidateModifyDirty()
    begin
        Check('ValidateModifyDirty', 'No');
    end;

    [Test]
    procedure InsertDirty()
    begin
        Check('InsertDirty', 'No');
    end;

    [Test]
    procedure RenameDirty()
    begin
        Check('RenameDirty', 'No');
    end;

    [Test]
    procedure InitModifyDirty()
    begin
        Check('InitModifyDirty', 'No');
    end;

    [Test]
    procedure ResetModifyDirty()
    begin
        Check('ResetModifyDirty', 'No');
    end;

    [Test]
    procedure SetLoadModifyDirty()
    begin
        Check('SetLoadModifyDirty', 'No');
    end;

    [Test]
    procedure LoadDirty()
    begin
        Check('LoadDirty', 'YesNo');
    end;

    [Test]
    procedure TransferDirty()
    begin
        Check('TransferDirty', 'No');
    end;

    [Test]
    procedure ModifyAssignDirty()
    begin
        Check('ModifyAssignDirty', 'No');
    end;

    [Test]
    procedure ModifyCopyDirty()
    begin
        Check('ModifyCopyDirty', 'No');
    end;

    [Test]
    procedure ModifyRefDirty()
    begin
        Check('ModifyRefDirty', 'No');
    end;

    [Test]
    procedure ModifyGetDirty()
    begin
        Check('ModifyGetDirty', 'No');
    end;

    [Test]
    procedure ModifyFindDirty()
    begin
        Check('ModifyFindDirty', 'No');
    end;

    [Test]
    procedure ReadChangedDirty()
    begin
        Check('ReadChangedDirty', 'Yes');
    end;

    [Test]
    procedure ReadSameDirty()
    begin
        Check('ReadSameDirty', 'No');
    end;

    [Test]
    procedure ReadGetDirty()
    begin
        Check('ReadGetDirty', 'No');
    end;

    [Test]
    procedure ReadCopyDirty()
    begin
        Check('ReadCopyDirty', 'No');
    end;

    [Test]
    procedure ModifyTwice()
    begin
        Check('ModifyTwice', 'YesNo');
    end;

    [Test]
    procedure ModifyThenAssign()
    begin
        Check('ModifyThenAssign', 'No');
    end;

    [Test]
    procedure InsertAssignDirty()
    begin
        Check('InsertAssignDirty', 'No');
    end;

    [Test]
    procedure ModifyTransfer()
    begin
        Check('ModifyTransfer', 'Yes');
    end;

    [Test]
    procedure ModifySetTable()
    begin
        Check('ModifySetTable', 'No');
    end;

    [Test]
    procedure ModifyInsert()
    begin
        Check('ModifyInsert', 'No');
    end;

    [Test]
    procedure GetClearDirty()
    begin
        Check('GetClearDirty', 'No');
    end;

    [Test]
    procedure ModifyClearDirty()
    begin
        Check('ModifyClearDirty', 'No');
    end;

    [Test]
    procedure FindDirty()
    begin
        Check('FindDirty', 'No');
    end;

    [Test]
    procedure FindOnlyDirty()
    begin
        Check('FindOnlyDirty', 'No');
    end;

    [Test]
    procedure FindSetDirty()
    begin
        Check('FindSetDirty', 'No');
    end;

    local procedure Check(Act: Text; Want: Text)
    var
        Callee: Text;
    begin
        foreach Callee in 'Codeunit,Interface,Page,EventFirst,EventSecond'.Split(',') do
            Assert.AreEqual(Want + '|' + Want + '|' + Want + '|', Caller.Answers(Act, Callee), Callee);
    end;
}
#endif
