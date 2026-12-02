// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-tablecaption-method
// Scope: in-scope
// Fixtures used: ALT Captioned (60830), ALT Universal (60000)
//
// TestRecordRecordId and TestRecordTriggers already call TableCaption(), but both
// only assert it is non-empty, and both use ALT Universal, which declares no
// Caption. Neither can tell a correct caption apart from the object name. These
// tests separate the two: ALT Captioned's name and Caption are different strings.

codeunit 56559 "Test Record TableCapti Caption"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure RecordRef_Caption_DeclaredCaption_ReturnsTheCaption()
    var
        Rec: Record "ALT Captioned";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Assert.AreEqual(
            'Captioned Fixture Table',
            RecRef.Caption(),
            'RecordRef.Caption() must return the table''s declared Caption');
    end;
}
