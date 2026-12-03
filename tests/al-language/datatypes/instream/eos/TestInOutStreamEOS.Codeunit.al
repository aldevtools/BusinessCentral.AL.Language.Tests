// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-data-type
// Scope: in-scope
// Fixtures used: ALT Blob (60008)

codeunit 56822 "Test InOutStream EOS"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure InOutStream_EOS_EmptyStream_ReturnsTrue()
    var
        BlobRec: Record "ALT Blob";
        OutStr: OutStream;
        InStr: InStream;
        ReadText: Text;
    begin
        Initialize();
        BlobRec.Code := 'T4';
        BlobRec.Data.CreateOutStream(OutStr);
        OutStr.WriteText('');
        BlobRec.Insert();
        BlobRec.Get('T4');
        BlobRec.CalcFields(Data);
        BlobRec.Data.CreateInStream(InStr);
        InStr.ReadText(ReadText);
        Assert.IsTrue(InStr.EOS(), 'EOS() must return true when stream is at end');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
