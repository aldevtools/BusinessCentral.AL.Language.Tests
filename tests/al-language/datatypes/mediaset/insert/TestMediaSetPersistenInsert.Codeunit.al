// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-importstream-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-insert-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/mediaset/mediaset-mediaid-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Media (60980), LT BR MediaSet Copy (82969); writer QV: MediaSet.Insert tests (QV_*)
// BC versions: 27.5+
//
// Companion of StefanMaron/BusinessCentral.AL.Runner#1773, which reports that AL Runner's
// MediaSet.ImportStream returns a non-null MediaId whose membership is then invisible to
// Count()/Item() after Modify()+Get() — while the single-value Media field (used here as
// the control, MediaSetPersistence_Media_ImportStream_ModifyThenGet_HasValueTrue) already
// round-trips correctly. These tests pin the correct (real BC) behavior of both field types
// across a write/re-read cycle, including the differential between MediaSet's returned
// import id (the set's own container id, same value MediaId() returns) and the per-item id
// Item() returns.
codeunit 56824 "Test MediaSet Persisten Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // Corpus issue 668 item 73 (writer br): Item() renumbers after Remove of the first item; a MediaSet field copied by assignment to the
    // same field of another row, to a field with the same id in another table, and to a field with another id.
    local procedure BrImport(var Rec: Record "ALT Media"; Payload: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        OutStr.WriteText(Payload);
        TempBlob.CreateInStream(InStr);
        Rec.Images.ImportStream(InStr, Payload);
    end;

    // Writer QV (AL Runner issue 5683): MediaSet.Insert with the id of a media of another record's MediaSet (Item(n) of that set).
    [Test]
    procedure QV_MediaSet_Insert_ItemOfAnotherRow()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "ALT Media";
        Target: Record "ALT Media";
        Item1: Guid;
    begin
        Initialize();
        Source.Code := 'QV1';
        Source.Insert();
        BrImport(Source, 'qv-source-bytes');
        Source.Modify();
        Item1 := Source.Images.Item(1);
        Target.Code := 'QV2';
        Target.Insert();
        Observer.Observe('target set id empty before', Format(IsNullGuid(Target.Images.MediaId())));
        Observer.Observe('insert', Format(Target.Images.Insert(Item1)));
        Observer.Observe('target count before modify', Format(Target.Images.Count()));
        Observer.Observe('target item1 before modify', Format(Target.Images.Item(1) = Item1));
        Observer.Observe('target set id empty after insert', Format(IsNullGuid(Target.Images.MediaId())));
        Target.Modify();
        Target.Get('QV2');
        Source.Get('QV1');
        Observer.Observe('target stored', Format(Target.Images.Count()) + '|' + Format(Target.Images.Item(1) = Item1));
        Observer.Observe('set ids differ', Format(Target.Images.MediaId() <> Source.Images.MediaId()));
        Observer.Observe('source stored', Format(Source.Images.Count()) + '|' + Format(Source.Images.Item(1) = Item1));
        Observer.Expect('target set id empty before', 'Yes');
        Observer.Expect('insert', 'Yes');
        Observer.Expect('target count before modify', '1');
        Observer.Expect('target item1 before modify', 'Yes');
        Observer.Expect('target set id empty after insert', 'No');
        Observer.Expect('target stored', '1|Yes');
        Observer.Expect('set ids differ', 'Yes');
        Observer.Expect('source stored', '1|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure QV_MediaSet_Insert_SameIdTwice()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "ALT Media";
        Target: Record "ALT Media";
        Item1: Guid;
    begin
        Initialize();
        Source.Code := 'QV3';
        Source.Insert();
        BrImport(Source, 'qv-twice-bytes');
        Source.Modify();
        Item1 := Source.Images.Item(1);
        Target.Code := 'QV4';
        Target.Insert();
        Observer.Observe('first insert', Format(Target.Images.Insert(Item1)));
        ClearLastError();
        Observer.Observe('second insert', Format(Target.Images.Insert(Item1)));
        Observer.ObserveError('second insert error');
        Observer.Observe('count', Format(Target.Images.Count()));
        Target.Modify();
        Target.Get('QV4');
        Observer.Observe('stored count', Format(Target.Images.Count()));
        // The id that the source set already holds, inserted into the source set itself.
        Observer.Observe('insert into own set', Format(Source.Images.Insert(Item1)));
        Observer.Observe('own set count', Format(Source.Images.Count()));
        Observer.Expect('first insert', 'Yes');
        Observer.Expect('second insert', 'No');
        Observer.Expect('second insert error|text', '');
        Observer.Expect('second insert error|code', '');
        Observer.Expect('count', '1');
        Observer.Expect('stored count', '1');
        Observer.Expect('insert into own set', 'No');
        Observer.Expect('own set count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure QV_MediaSet_Insert_RecordNotInserted()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "ALT Media";
        Target: Record "ALT Media";
        Item1: Guid;
    begin
        Initialize();
        Source.Code := 'QV5';
        Source.Insert();
        BrImport(Source, 'qv-new-row-bytes');
        Source.Modify();
        Item1 := Source.Images.Item(1);
        Target.Init();
        Target.Code := 'QV6';
        ClearLastError();
        Observer.Observe('insert', Format(Target.Images.Insert(Item1)));
        Observer.ObserveError('insert error');
        Observer.Observe('count', Format(Target.Images.Count()));
        Target.Insert();
        Target.Get('QV6');
        Observer.Observe('stored', Format(Target.Images.Count()) + '|' + Format(Target.Images.Count() = 1));
        if Target.Images.Count() = 1 then
            Observer.Observe('stored item', Format(Target.Images.Item(1) = Item1));
        Observer.Expect('insert', 'Yes');
        Observer.Expect('insert error|text', '');
        Observer.Expect('insert error|code', '');
        Observer.Expect('count', '1');
        Observer.Expect('stored', '1|Yes');
        Observer.Expect('stored item', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure QV_MediaSet_Insert_UnknownAndNullId()
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT Media";
        NullId: Guid;
    begin
        Initialize();
        Target.Code := 'QV7';
        Target.Insert();
        ClearLastError();
        Observer.Observe('unknown id', Format(Target.Images.Insert(CreateGuid())));
        Observer.ObserveError('unknown id error');
        Observer.Observe('count after unknown', Format(Target.Images.Count()));
        ClearLastError();
        Observer.Observe('null id', Format(Target.Images.Insert(NullId)));
        Observer.ObserveError('null id error');
        Observer.Observe('count after null', Format(Target.Images.Count()));
        Observer.Expect('unknown id', 'No');
        Observer.Expect('unknown id error|text', '');
        Observer.Expect('unknown id error|code', '');
        Observer.Expect('count after unknown', '0');
        Observer.Expect('null id', 'No');
        Observer.Expect('null id error|text', '');
        Observer.Expect('null id error|code', '');
        Observer.Expect('count after null', '0');
        Observer.Verify();
    end;

    [Test]
    procedure QV_MediaSet_Insert_SourceRemovesAfterwards()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "ALT Media";
        Target: Record "LT BR MediaSet Copy";
        Item1: Guid;
    begin
        Initialize();
        Target.DeleteAll();
        Source.Code := 'QV8';
        Source.Insert();
        BrImport(Source, 'qv-other-table-bytes');
        Source.Modify();
        Item1 := Source.Images.Item(1);
        Target.Code := 'QV8';
        Target.Insert();
        Observer.Observe('insert other table', Format(Target.Images.Insert(Item1)));
        Observer.Observe('insert other field', Format(Target.Other.Insert(Item1)));
        Target.Modify();
        Observer.Observe('source remove', Format(Source.Images.Remove(Item1)));
        Source.Modify();
        Source.Get('QV8');
        Target.Get('QV8');
        Observer.Observe('source count', Format(Source.Images.Count()));
        Observer.Observe('target images', Format(Target.Images.Count()) + '|' + Format(Target.Images.Count() = 1));
        Observer.Observe('target other', Format(Target.Other.Count()));
        if Target.Images.Count() = 1 then
            Observer.Observe('target item', Format(Target.Images.Item(1) = Item1));
        Observer.Expect('insert other table', 'Yes');
        Observer.Expect('insert other field', 'Yes');
        Observer.Expect('source remove', 'Yes');
        Observer.Expect('source count', '0');
        Observer.Expect('target images', '1|Yes');
        Observer.Expect('target other', '1');
        Observer.Expect('target item', 'Yes');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
