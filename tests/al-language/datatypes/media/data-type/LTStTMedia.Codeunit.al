// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer", System Application "Base64 Convert" and "Temp Blob"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 74204 "LT StT Media"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fresh(var Rec: Record "LT StT Rec")
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Insert();
    end;

    // a valid 1x1 png
    local procedure PngIn(var TempBlob: Codeunit "Temp Blob"; var Ins: InStream)
    var
        Base64: Codeunit "Base64 Convert";
        Out: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(Out);
        Base64.FromBase64('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==', Out);
        TempBlob.CreateInStream(Ins);
    end;

    [Test]
    procedure MediaEmpty()
    var
        Rec: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        Fresh(Rec);
        Observer.Observe('hasvalue', Format(Rec.Pic.HasValue()));
        Id := Rec.Pic.MediaId();
        Observer.Observe('mediaid-null', Format(IsNullGuid(Id)));
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('mediaid-null', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MediaImportEmptyDescription()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Id: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Id := Rec.Pic.ImportStream(Ins, '');
        Rec.Modify();
        Observer.Observe('hasvalue', Format(Rec.Pic.HasValue()));
        Observer.Observe('null', Format(IsNullGuid(Id)));
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('null', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure MediaImportEmptyStream()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Id: Guid;
    begin
        Fresh(Rec);
        TempBlob.CreateInStream(Ins);
        Id := Rec.Pic.ImportStream(Ins, 'empty');
        Observer.Observe('import-empty', 'no error');
        Observer.Observe('hasvalue', Format(Rec.Pic.HasValue()));
        Observer.Expect('import-empty', 'no error');
        Observer.Expect('hasvalue', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure MediaImportNonImageStream()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        Id: Guid;
    begin
        Fresh(Rec);
        TempBlob.CreateOutStream(Out);
        Out.WriteText('this is not an image');
        TempBlob.CreateInStream(Ins);
        Id := Rec.Pic.ImportStream(Ins, 'text');
        Rec.Modify();
        Observer.Observe('hasvalue', Format(Rec.Pic.HasValue()));
        Observer.Expect('hasvalue', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MediaExportAfterReload()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        TempBlob2: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Out: OutStream;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Rec.Pic.ImportStream(Ins, 'desc', 'image/png');
        Rec.Modify();
        Rec2.Get(1);
        Observer.Observe('hasvalue', Format(Rec2.Pic.HasValue()));
        Observer.Observe('mediaid-equal', Format(Rec2.Pic.MediaId() = Rec.Pic.MediaId()));
        TempBlob2.CreateOutStream(Out);
        Rec2.Pic.ExportStream(Out);
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('mediaid-equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MediaReimportReplaces()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        First: Guid;
        Second: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        First := Rec.Pic.ImportStream(Ins, 'one');
        Rec.Modify();
        PngIn(TempBlob, Ins);
        Second := Rec.Pic.ImportStream(Ins, 'two');
        Rec.Modify();
        Observer.Observe('ids-differ', Format(First <> Second));
        Observer.Observe('current-is-second', Format(Rec.Pic.MediaId() = Second));
        Observer.Expect('ids-differ', 'Yes');
        Observer.Expect('current-is-second', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MediaOnTemporaryRecord()
    var
        Temp: Record "LT StT Rec" temporary;
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Id: Guid;
    begin
        Temp.Init();
        Temp.Id := 1;
        Temp.Insert();
        PngIn(TempBlob, Ins);
        Id := Temp.Pic.ImportStream(Ins, 'tmp');
        Observer.Observe('temp-import', 'no error');
        Observer.Expect('temp-import', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSetEmpty()
    var
        Rec: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
    begin
        Fresh(Rec);
        Observer.Observe('count', Format(Rec.Pics.Count()));
        asserterror Observer.Observe('item1', Format(IsNullGuid(Rec.Pics.Item(1))));
        Observer.ObserveError('item1');
        asserterror Observer.Observe('item0', Format(IsNullGuid(Rec.Pics.Item(0))));
        Observer.ObserveError('item0');
        Observer.Expect('count', '0');
        Observer.Expect('item1|text', 'Argument was out of range: index.');
        Observer.Expect('item1|code', 'ArgumentOutOfRange');
        Observer.Expect('item0|text', 'The parameter index must have a value greater than zero.');
        Observer.Expect('item0|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSetImportThreeArgs()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Id: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Id := Rec.Pics.ImportStream(Ins, 'one', 'image/png');
        Rec.Modify();
        Observer.Observe('count', Format(Rec.Pics.Count()));
        PngIn(TempBlob, Ins);
        Id := Rec.Pics.ImportStream(Ins, 'two', 'image/png');
        Rec.Modify();
        Observer.Observe('count2', Format(Rec.Pics.Count()));
        Observer.Expect('count', '1');
        Observer.Expect('count2', '2');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSetImportTwiceAdds()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        A: Guid;
        B: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        A := Rec.Pics.ImportStream(Ins, 'one');
        PngIn(TempBlob, Ins);
        B := Rec.Pics.ImportStream(Ins, 'two');
        Rec.Modify();
        Observer.Observe('count', Format(Rec.Pics.Count()));
        Observer.Observe('ids-differ', Format(A <> B));
        Observer.Observe('item1-is-a', Format(Rec.Pics.Item(1) = A));
        Observer.Observe('item2-is-b', Format(Rec.Pics.Item(2) = B));
        asserterror Observer.Observe('item3', Format(Rec.Pics.Item(3) = A));
        Observer.ObserveError('item3');
        asserterror Observer.Observe('item0', Format(Rec.Pics.Item(0) = A));
        Observer.ObserveError('item0');
        Observer.Expect('count', '2');
        Observer.Expect('ids-differ', 'No');
        Observer.Expect('item1-is-a', 'No');
        Observer.Expect('item2-is-b', 'No');
        Observer.Expect('item3|text', 'Argument was out of range: index.');
        Observer.Expect('item3|code', 'ArgumentOutOfRange');
        Observer.Expect('item0|text', 'The parameter index must have a value greater than zero.');
        Observer.Expect('item0|code', 'IndexOutOfBounds');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSetPersistsAcrossGet()
    var
        Rec: Record "LT StT Rec";
        Rec2: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        A: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        A := Rec.Pics.ImportStream(Ins, 'a');
        Rec.Modify();
        Rec2.Get(1);
        Observer.Observe('count', Format(Rec2.Pics.Count()));
        Observer.Observe('item1', Format(Rec2.Pics.Item(1) = A));
        Observer.Expect('count', '1');
        Observer.Expect('item1', 'No');
        Observer.Verify();
    end;
}
