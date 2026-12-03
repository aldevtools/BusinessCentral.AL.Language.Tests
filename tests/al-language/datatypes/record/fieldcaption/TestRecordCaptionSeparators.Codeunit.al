// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-tablecaption-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldcaption-method
// Scope: in-scope
// Fixtures used: ALT Separator Captioned (60026), ALT Separator Captioned Ext (60026),
//                ALT Separator Caption Query (60023)
//
// A declared Caption is stored as a multi-language value, whose own syntax uses ';', '='
// and a leading '"'. These tests pin that a caption containing any of them is returned
// whole: 'Before; after' is not cut at the ';', and '"Quoted" start' keeps its quotes.

codeunit 60038 "Test Record Caption Separators"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Record_FieldCaption_CaptionWithSemicolon_ReturnsWholeCaption()
    var
        Rec: Record "ALT Separator Captioned";
    begin
        Assert.AreEqual('Left; right', Rec.FieldCaption("Entry No."),
            'FieldCaption() must return the whole declared Caption, including the text after ";"');
    end;

    [Test]
    procedure Record_FieldCaption_CaptionStartingWithQuote_KeepsTheQuotes()
    var
        Rec: Record "ALT Separator Captioned";
    begin
        Assert.AreEqual('"Quoted" start', Rec.FieldCaption("Quoted Start"),
            'FieldCaption() must return a Caption that opens with a double quote unchanged');
    end;

    [Test]
    procedure Record_FieldCaption_CaptionWithEqualsSign_ReturnsWholeCaption()
    var
        Rec: Record "ALT Separator Captioned";
    begin
        Assert.AreEqual('Rate = 5%', Rec.FieldCaption("Equals Sign"),
            'FieldCaption() must return a Caption containing "=" unchanged');
    end;

    [Test]
    procedure Record_FieldCaption_ModifiedCaptionWithSemicolonAndQuotes_ReturnsWholeCaption()
    var
        Rec: Record "ALT Separator Captioned";
    begin
        Assert.AreEqual('Changed; by "extension"', Rec.FieldCaption("Modified Field"),
            'FieldCaption() must return the whole Caption a tableextension set through modify()');
    end;
}
