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
codeunit 56826 "Test MediaSet Persiste General"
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

    [TryFunction]
    local procedure BrTryAssign(var Target: Record "LT BR MediaSet Copy"; var Source: Record "ALT Media"; SameId: Boolean)
    begin
        if SameId then
            Target.Images := Source.Images
        else
            Target.Other := Source.Images;
    end;

    [Test]
    procedure MediaSet_CopyToSameFieldOfAnotherRow()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "ALT Media";
        Target: Record "ALT Media";
    begin
        Initialize();
        Source.Code := 'BR2';
        Source.Insert();
        BrImport(Source, 'copy-bytes');
        Source.Modify();
        Target.Code := 'BR3';
        Target.Insert();
        Target.Images := Source.Images;
        Observer.Observe('assigned count', Format(Target.Images.Count()));
        Target.Modify();
        Target.Get('BR3');
        Observer.Observe('stored', Format(Target.Images.Count()) + '|' + Format(Target.Images.Item(1) = Source.Images.Item(1)) + '|' + Format(Target.Images.MediaId() = Source.Images.MediaId()));
        Observer.Expect('assigned count', '1');
        Observer.Expect('stored', '1|Yes|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_CopyToSameFieldIdOfAnotherTable()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "ALT Media";
        Target: Record "LT BR MediaSet Copy";
    begin
        Initialize();
        Target.DeleteAll();
        Source.Code := 'BR4';
        Source.Insert();
        BrImport(Source, 'copy-bytes');
        Source.Modify();
        Target.Code := 'BR4';
        Target.Insert();
        ClearLastError();
        if BrTryAssign(Target, Source, true) then
            Observer.Observe('assign', 'ok|' + Format(Target.Images.Count()))
        else
            Observer.Observe('assign', 'error|' + GetLastErrorText() + '|' + GetLastErrorCode());
        Target.Modify();
        Target.Get('BR4');
        Observer.Observe('stored', Format(Target.Images.Count()));
        Observer.Expect('assign', 'ok|1');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_CopyToOtherFieldIdOfAnotherTable()
    var
        Observer: Codeunit "Probe Observer";
        Source: Record "ALT Media";
        Target: Record "LT BR MediaSet Copy";
    begin
        Initialize();
        Target.DeleteAll();
        Source.Code := 'BR5';
        Source.Insert();
        BrImport(Source, 'copy-bytes');
        Source.Modify();
        Target.Code := 'BR5';
        Target.Insert();
        ClearLastError();
        if BrTryAssign(Target, Source, false) then
            Observer.Observe('assign', 'ok|' + Format(Target.Other.Count()))
        else
            Observer.Observe('assign', 'error|' + GetLastErrorText() + '|' + GetLastErrorCode());
        Target.Modify();
        Target.Get('BR5');
        Observer.Observe('stored', Format(Target.Other.Count()));
        Observer.Expect('assign', 'ok|1');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
