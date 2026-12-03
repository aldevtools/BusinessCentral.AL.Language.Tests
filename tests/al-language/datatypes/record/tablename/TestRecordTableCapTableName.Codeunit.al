// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-tablecaption-method
// Scope: in-scope
// Fixtures used: ALT Captioned (60830), ALT Universal (60000)
//
// TestRecordRecordId and TestRecordTriggers already call TableCaption(), but both
// only assert it is non-empty, and both use ALT Universal, which declares no
// Caption. Neither can tell a correct caption apart from the object name. These
// tests separate the two: ALT Captioned's name and Caption are different strings.

codeunit 56558 "Test Record TableCap TableName"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Record_TableName_DeclaredCaption_StillReturnsTheName()
    var
        Rec: Record "ALT Captioned";
    begin
        // Negative direction: TableName() is unaffected by the Caption. Without this,
        // an implementation that answered both from the caption would pass the test
        // above.
        Assert.AreEqual(
            'ALT Captioned',
            Rec.TableName(),
            'TableName() must return the object name, not the declared Caption');
    end;
}
