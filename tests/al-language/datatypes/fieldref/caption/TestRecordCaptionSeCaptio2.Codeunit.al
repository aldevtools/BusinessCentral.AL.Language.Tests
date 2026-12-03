// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-tablecaption-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldcaption-method
// Scope: in-scope
// Fixtures used: ALT Separator Captioned (60026), ALT Separator Captioned Ext (60026),
//                ALT Separator Caption Query (60023)
//
// A declared Caption is stored as a multi-language value, whose own syntax uses ';', '='
// and a leading '"'. These tests pin that a caption containing any of them is returned
// whole: 'Before; after' is not cut at the ';', and '"Quoted" start' keeps its quotes.

codeunit 56515 "Test Record Caption Se Captio2"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure FieldRef_Caption_CaptionWithSemicolon_ReturnsWholeCaption()
    var
        Rec: Record "ALT Separator Captioned";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.GetTable(Rec);
        FldRef := RecRef.Field(Rec.FieldNo("Entry No."));
        Assert.AreEqual('Left; right', FldRef.Caption(),
            'FieldRef.Caption() must return the whole declared Caption, including the text after ";"');
    end;
}
