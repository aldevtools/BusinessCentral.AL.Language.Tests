// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer", System Application "Base64 Convert" and "Temp Blob"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56819 "LT StT Media ImportStream2"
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
    procedure MediaSetImportStream()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Id: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Id := Rec.Pics.ImportStream(Ins, 'one');
        Observer.Observe('returned-null', Format(IsNullGuid(Id)));
        Observer.Observe('count-before-modify', Format(Rec.Pics.Count()));
        Rec.Modify();
        Observer.Observe('count', Format(Rec.Pics.Count()));
        Observer.Observe('item1-is-returned', Format(Rec.Pics.Item(1) = Id));
        Observer.Observe('mediasetid-null', Format(IsNullGuid(Rec.Pics.MediaId())));
        Observer.Expect('returned-null', 'No');
        Observer.Expect('count-before-modify', '1');
        Observer.Expect('count', '1');
        Observer.Expect('item1-is-returned', 'No');
        Observer.Expect('mediasetid-null', 'No');
        Observer.Verify();
    end;
}
