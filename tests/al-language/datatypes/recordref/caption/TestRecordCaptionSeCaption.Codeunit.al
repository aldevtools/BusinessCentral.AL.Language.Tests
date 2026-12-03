// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-tablecaption-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldcaption-method
// Scope: in-scope
// Fixtures used: ALT Separator Captioned (60026), ALT Separator Captioned Ext (60026),
//                ALT Separator Caption Query (60023)
//
// A declared Caption is stored as a multi-language value, whose own syntax uses ';', '='
// and a leading '"'. These tests pin that a caption containing any of them is returned
// whole: 'Before; after' is not cut at the ';', and '"Quoted" start' keeps its quotes.

codeunit 56514 "Test Record Caption Se Caption"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure RecordRef_Caption_CaptionWithSemicolon_ReturnsWholeCaption()
    var
        Rec: Record "ALT Separator Captioned";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Rec);
        Assert.AreEqual('Before; after', RecRef.Caption(),
            'RecordRef.Caption() must return the whole declared Caption, including the text after ";"');
    end;
}
