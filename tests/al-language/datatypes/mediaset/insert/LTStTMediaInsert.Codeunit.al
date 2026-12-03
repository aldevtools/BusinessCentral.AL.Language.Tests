// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer", System Application "Base64 Convert" and "Temp Blob"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56818 "LT StT Media Insert"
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
    procedure MediaSetInsertRemove()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        A: Guid;
        B: Guid;
        Removed: Boolean;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        A := Rec.Pic.ImportStream(Ins, 'media');
        Rec.Modify();
        Rec.Pics.Insert(A);
        Observer.Observe('count-after-insert', Format(Rec.Pics.Count()));
        Rec.Modify();
        Observer.Observe('count-after-modify', Format(Rec.Pics.Count()));
        Observer.Observe('item1-is-a', Format(Rec.Pics.Item(1) = A));
        Removed := Rec.Pics.Remove(A);
        Observer.Observe('removed', Format(Removed));
        Observer.Observe('count-after-remove', Format(Rec.Pics.Count()));
        Removed := Rec.Pics.Remove(A);
        Observer.Observe('removed-again', Format(Removed));
        Removed := Rec.Pics.Remove(B);
        Observer.Observe('removed-null', Format(Removed));
        Observer.Expect('count-after-insert', '1');
        Observer.Expect('count-after-modify', '1');
        Observer.Expect('item1-is-a', 'Yes');
        Observer.Expect('removed', 'Yes');
        Observer.Expect('count-after-remove', '0');
        Observer.Expect('removed-again', 'No');
        Observer.Expect('removed-null', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSetInsertNullAndUnknown()
    var
        Rec: Record "LT StT Rec";
        Observer: Codeunit "Probe Observer";
        Null: Guid;
        Unknown: Guid;
        Ok: Boolean;
    begin
        Fresh(Rec);
        Evaluate(Unknown, '{11111111-2222-3333-4444-555555555555}');
        Ok := Rec.Pics.Insert(Null);
        Observer.Observe('insert-null', 'no error');
        Ok := Rec.Pics.Insert(Unknown);
        Observer.Observe('insert-unknown', 'no error');
        Observer.Observe('count', Format(Rec.Pics.Count()));
        Observer.Expect('insert-null', 'no error');
        Observer.Expect('insert-unknown', 'no error');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSetInsertSameTwice()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        A: Guid;
        Ok: Boolean;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        A := Rec.Pic.ImportStream(Ins, 'media');
        Rec.Modify();
        Ok := Rec.Pics.Insert(A);
        Observer.Observe('first', Format(Ok));
        Ok := Rec.Pics.Insert(A);
        Observer.Observe('second', Format(Ok));
        Observer.Observe('count', Format(Rec.Pics.Count()));
        Observer.Expect('first', 'Yes');
        Observer.Expect('second', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;
}
