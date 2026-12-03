// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-tablecaption-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldcaption-method
// Scope: in-scope
// Fixtures used: ALT Separator Captioned (60026), ALT Separator Captioned Ext (60026),
//                ALT Separator Caption Query (60023)
//
// A declared Caption is stored as a multi-language value, whose own syntax uses ';', '='
// and a leading '"'. These tests pin that a caption containing any of them is returned
// whole: 'Before; after' is not cut at the ';', and '"Quoted" start' keeps its quotes.

codeunit 56517 "Test Record Caption FieldName"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Record_FieldName_CaptionWithSemicolon_StillReturnsTheName()
    var
        Rec: Record "ALT Separator Captioned";
    begin
        Assert.AreEqual('Entry No.', Rec.FieldName("Entry No."),
            'FieldName() must return the field name, not the declared Caption');
    end;
}
