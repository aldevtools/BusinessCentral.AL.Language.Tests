// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup (60019); tables 62032 and 62033, queries 62034 and 62035 and the translation files of
//   AL Language XApp D (LocXlfSourceMarkupXd.al); objects 62039 to 62044 and the translation files of AL Language Twin Alpha
//   (LocXlfEnglishFallback.al, LocXlfFileOrder.al: objects 62045 to 62054, pages 62265 to 62275); objects 62067 to 62070 and the files of AL Language Twin Ext
//   (LocXlfFileOrderExt.al). Three apps that the main test app depends on and that no other test reads captions of.
// Area: what may stand inside the `<source>` of a unit of a translation file, by element, place and reader. Each language has a file
//   with one form. Every file has a unit for `First`, and most also for `Odd` and `Last`. `None` has one in the de-CH file and in the first
//   da-DK file, whose target must never show, and none elsewhere.
//   Then which file gives each text instead of a file that BC does not read, by reader, and two units with one id.
// Probe: al-runner issue 7401. Values: measured on a local BC 28.5, not taken from a CI result of this pull request.
// BC versions: 27 - 29
codeunit 62036 "LOC XlfSrc Markup Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FieldCaption_XliffSource_ElementInSource()
    // An element inside the `<source>` of a unit: BC reads no unit of that file.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('g', FieldCaptions(1036));
        Observer.Observe('x', FieldCaptions(1040));
        Observer.Observe('b', FieldCaptions(1046));
        Observer.Observe('x alone', FieldCaptions(1043));
        Observer.Observe('g in source and target', FieldCaptions(1035));
        Observer.Observe('g, no target', FieldCaptions(1045));
        Observer.Observe('g, translate=no', FieldCaptions(1029));
        Observer.Observe('g, target first', FieldCaptions(1055));
        Observer.Observe('g in a repeated id', FieldCaptions(1058));
        Observer.Observe('g, file of another app', FieldCaptions(1050));
        Observer.Expect('g', 'First C | Odd C | Last C | None C');
        Observer.Expect('x', 'First C | Odd C | Last C | None C');
        Observer.Expect('b', 'First C | Odd C | Last C | None C');
        Observer.Expect('x alone', 'First C | Odd C | Last C | None C');
        Observer.Expect('g in source and target', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, no target', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, translate=no', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, target first', 'First C | Odd C | Last C | None C');
        Observer.Expect('g in a repeated id', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, file of another app', 'First C | Odd C | Last C | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_ElementInSource()
    // An element inside the `<source>` of a unit: BC reads no unit of that file.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('g', FlowCaptions(1036));
        Observer.Observe('x', FlowCaptions(1040));
        Observer.Observe('b', FlowCaptions(1046));
        Observer.Observe('x alone', FlowCaptions(1043));
        Observer.Observe('g in source and target', FlowCaptions(1035));
        Observer.Observe('g, no target', FlowCaptions(1045));
        Observer.Observe('g, translate=no', FlowCaptions(1029));
        Observer.Observe('g, target first', FlowCaptions(1055));
        Observer.Observe('g in a repeated id', FlowCaptions(1058));
        Observer.Observe('g, file of another app', FlowCaptions(1050));
        Observer.Expect('g', 'First C | Odd C | Last C | None C');
        Observer.Expect('x', 'First C | Odd C | Last C | None C');
        Observer.Expect('b', 'First C | Odd C | Last C | None C');
        Observer.Expect('x alone', 'First C | Odd C | Last C | None C');
        Observer.Expect('g in source and target', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, no target', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, translate=no', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, target first', 'First C | Odd C | Last C | None C');
        Observer.Expect('g in a repeated id', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, file of another app', 'First C | Odd C | Last C | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_ElementInSource()
    // An element inside the `<source>` of a unit: BC reads no unit of that file.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('g', NormalCaptions(1036));
        Observer.Observe('x', NormalCaptions(1040));
        Observer.Observe('b', NormalCaptions(1046));
        Observer.Observe('x alone', NormalCaptions(1043));
        Observer.Observe('g in source and target', NormalCaptions(1035));
        Observer.Observe('g, no target', NormalCaptions(1045));
        Observer.Observe('g, translate=no', NormalCaptions(1029));
        Observer.Observe('g, target first', NormalCaptions(1055));
        Observer.Observe('g in a repeated id', NormalCaptions(1058));
        Observer.Observe('g, file of another app', NormalCaptions(1050));
        Observer.Expect('g', 'First C | Odd C | Last C | None C');
        Observer.Expect('x', 'First C | Odd C | Last C | None C');
        Observer.Expect('b', 'First C | Odd C | Last C | None C');
        Observer.Expect('x alone', 'First C | Odd C | Last C | None C');
        Observer.Expect('g in source and target', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, no target', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, translate=no', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, target first', 'First C | Odd C | Last C | None C');
        Observer.Expect('g in a repeated id', 'First C | Odd C | Last C | None C');
        Observer.Expect('g, file of another app', 'First C | Odd C | Last C | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_ElementOutsideSource()
    // An element in an `<alt-trans>`, a `<note>`, a second `<source>` or a second `<file>` does not matter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('g in alt-trans', FieldCaptions(1038));
        Observer.Observe('g in a note', FieldCaptions(1053));
        Observer.Observe('g in a second source', FieldCaptions(1032));
        Observer.Observe('g in a second file', FieldCaptions(1049));
        Observer.Expect('g in alt-trans', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a note', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a second source', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a second file', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_ElementOutsideSource()
    // An element in an `<alt-trans>`, a `<note>`, a second `<source>` or a second `<file>` does not matter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('g in alt-trans', FlowCaptions(1038));
        Observer.Observe('g in a note', FlowCaptions(1053));
        Observer.Observe('g in a second source', FlowCaptions(1032));
        Observer.Observe('g in a second file', FlowCaptions(1049));
        Observer.Expect('g in alt-trans', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a note', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a second source', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a second file', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_ElementOutsideSource()
    // An element in an `<alt-trans>`, a `<note>`, a second `<source>` or a second `<file>` does not matter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('g in alt-trans', NormalCaptions(1038));
        Observer.Observe('g in a note', NormalCaptions(1053));
        Observer.Observe('g in a second source', NormalCaptions(1032));
        Observer.Observe('g in a second file', NormalCaptions(1049));
        Observer.Expect('g in alt-trans', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a note', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a second source', 'First T | Odd T | Last T | None C');
        Observer.Expect('g in a second file', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_CommentInSource()
    // A comment, CDATA or processing instruction in a `<source>` cuts nothing: the text around it is one source text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('comment in the middle', FieldCaptions(1051));
        Observer.Observe('comment alone', FieldCaptions(1062));
        Observer.Observe('old text, comment, text', FieldCaptions(1063));
        Observer.Observe('CDATA', FieldCaptions(1048));
        Observer.Observe('processing instruction', FieldCaptions(1039));
        Observer.Expect('comment in the middle', 'First T | Odd T | Last T | None C');
        Observer.Expect('comment alone', 'First T | Odd C | Last T | None C');
        Observer.Expect('old text, comment, text', 'First T | Odd C | Last T | None C');
        Observer.Expect('CDATA', 'First T | Odd T | Last T | None C');
        Observer.Expect('processing instruction', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_CommentInSource()
    // A comment, CDATA or processing instruction in a `<source>` cuts nothing: the text around it is one source text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('comment in the middle', FlowCaptions(1051));
        Observer.Observe('comment alone', FlowCaptions(1062));
        Observer.Observe('old text, comment, text', FlowCaptions(1063));
        Observer.Observe('CDATA', FlowCaptions(1048));
        Observer.Observe('processing instruction', FlowCaptions(1039));
        Observer.Expect('comment in the middle', 'First T | Odd T | Last T | None C');
        Observer.Expect('comment alone', 'First T | Odd C | Last T | None C');
        Observer.Expect('old text, comment, text', 'First T | Odd C | Last T | None C');
        Observer.Expect('CDATA', 'First T | Odd T | Last T | None C');
        Observer.Expect('processing instruction', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_CommentInSource()
    // A comment, CDATA or processing instruction in a `<source>` cuts nothing: the text around it is one source text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('comment in the middle', NormalCaptions(1051));
        Observer.Observe('comment alone', NormalCaptions(1062));
        Observer.Observe('old text, comment, text', NormalCaptions(1063));
        Observer.Observe('CDATA', NormalCaptions(1048));
        Observer.Observe('processing instruction', NormalCaptions(1039));
        Observer.Expect('comment in the middle', 'First T | Odd T | Last T | None C');
        Observer.Expect('comment alone', 'First T | Odd C | Last T | None C');
        Observer.Expect('old text, comment, text', 'First T | Odd C | Last T | None C');
        Observer.Expect('CDATA', 'First T | Odd T | Last T | None C');
        Observer.Expect('processing instruction', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_OtherFileOfTheLanguage()
    // A file that is not read leaves the text to the file of the primary language, or to a second file of its culture.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('de-CH: g', FieldCaptions(2055));
        Observer.Observe('de-DE: regular', FieldCaptions(1031));
        Observer.Observe('da-DK: g, and a regular file', FieldCaptions(1030));
        Observer.Expect('de-CH: g', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-DE: regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('da-DK: g, and a regular file', 'First T2 | Odd T2 | Last T2 | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_OtherFileOfTheLanguage()
    // A file that is not read leaves the text to the file of the primary language, or to a second file of its culture.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('de-CH: g', FlowCaptions(2055));
        Observer.Observe('de-DE: regular', FlowCaptions(1031));
        Observer.Observe('da-DK: g, and a regular file', FlowCaptions(1030));
        Observer.Expect('de-CH: g', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-DE: regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('da-DK: g, and a regular file', 'First T2 | Odd T2 | Last T2 | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_OtherFileOfTheLanguage()
    // A file that is not read leaves the text to the file of the primary language, or to a second file of its culture.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('de-CH: g', NormalCaptions(2055));
        Observer.Observe('de-DE: regular', NormalCaptions(1031));
        Observer.Observe('da-DK: g, and a regular file', NormalCaptions(1030));
        Observer.Expect('de-CH: g', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-DE: regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('da-DK: g, and a regular file', 'First T2 | Odd T2 | Last T2 | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_FileOfAnotherRegion()
    // A file for another region does not stand in for a file of the language that BC does not read.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('es-ES: g, es-MX regular', FieldCaptions(3082));
        Observer.Observe('es-MX: regular', FieldCaptions(2058));
        Observer.Observe('de-CH: g, de-DE and de-AT regular', FieldCaptions(2055));
        Observer.Observe('de-AT: regular', FieldCaptions(3079));
        Observer.Expect('es-ES: g, es-MX regular', 'First C | Odd C | Last C | None C');
        Observer.Expect('es-MX: regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-CH: g, de-DE and de-AT regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-AT: regular', 'First AT | Odd AT | Last AT | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_FileOfAnotherRegion()
    // A file for another region does not stand in for a file of the language that BC does not read.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('es-ES: g, es-MX regular', FlowCaptions(3082));
        Observer.Observe('es-MX: regular', FlowCaptions(2058));
        Observer.Observe('de-CH: g, de-DE and de-AT regular', FlowCaptions(2055));
        Observer.Observe('de-AT: regular', FlowCaptions(3079));
        Observer.Expect('es-ES: g, es-MX regular', 'First C | Odd C | Last C | None C');
        Observer.Expect('es-MX: regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-CH: g, de-DE and de-AT regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-AT: regular', 'First AT | Odd AT | Last AT | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_FileOfAnotherRegion()
    // A file for another region does not stand in for a file of the language that BC does not read.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('es-ES: g, es-MX regular', NormalCaptions(3082));
        Observer.Observe('es-MX: regular', NormalCaptions(2058));
        Observer.Observe('de-CH: g, de-DE and de-AT regular', NormalCaptions(2055));
        Observer.Observe('de-AT: regular', NormalCaptions(3079));
        Observer.Expect('es-ES: g, es-MX regular', 'First C | Odd C | Last C | None C');
        Observer.Expect('es-MX: regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-CH: g, de-DE and de-AT regular', 'First T | Odd T | Last T | None C');
        Observer.Expect('de-AT: regular', 'First AT | Odd AT | Last AT | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_FileOfAnotherApp()
    // A file whose `original` names another app, without an element in a `<source>`: the control for the file of another app above.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('regular file of another app', FieldCaptions(1026));
        Observer.Expect('regular file of another app', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_FileOfAnotherApp()
    // A file whose `original` names another app, without an element in a `<source>`: the control for the file of another app above.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('regular file of another app', FlowCaptions(1026));
        Observer.Expect('regular file of another app', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_FileOfAnotherApp()
    // A file whose `original` names another app, without an element in a `<source>`: the control for the file of another app above.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('regular file of another app', NormalCaptions(1026));
        Observer.Expect('regular file of another app', 'First T | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_UnitWithoutTranslate()
    // A unit without a `translate` attribute, alone in the file or beside units with one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('no translate', FieldCaptions(1061));
        Observer.Observe('none, yes, Yes', FieldCaptions(1060));
        Observer.Expect('no translate', 'First C | Odd C | Last C | None C');
        Observer.Expect('none, yes, Yes', 'First C | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_UnitWithoutTranslate()
    // A unit without a `translate` attribute, alone in the file or beside units with one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('no translate', FlowCaptions(1061));
        Observer.Observe('none, yes, Yes', FlowCaptions(1060));
        Observer.Expect('no translate', 'First C | Odd C | Last C | None C');
        Observer.Expect('none, yes, Yes', 'First C | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_UnitWithoutTranslate()
    // A unit without a `translate` attribute, alone in the file or beside units with one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('no translate', NormalCaptions(1061));
        Observer.Observe('none, yes, Yes', NormalCaptions(1060));
        Observer.Expect('no translate', 'First C | Odd C | Last C | None C');
        Observer.Expect('none, yes, Yes', 'First C | Odd T | Last T | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_EnglishFile()
    // An en-US file with an element in a `<source>`.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('en-US: g', FieldCaptions(1033));
        Observer.Expect('en-US: g', 'First C | Odd C | Last C | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_EnglishFile()
    // An en-US file with an element in a `<source>`.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('en-US: g', FlowCaptions(1033));
        Observer.Expect('en-US: g', 'First C | Odd C | Last C | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_EnglishFile()
    // An en-US file with an element in a `<source>`.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('en-US: g', NormalCaptions(1033));
        Observer.Expect('en-US: g', 'First C | Odd C | Last C | None C');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_EnglishFileForADroppedFile()
    // The file of the language is not read, the en-US file is: it gives the text. A text without a unit there keeps its source.
    var
        R: Record "LOC XlfEn Row";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g', R.FieldCaption("First") + ' | ' + R.FieldCaption("None"));
        GlobalLanguage(3079);
        Observer.Observe('de-AT, de-DE: g', R.FieldCaption("First") + ' | ' + R.FieldCaption("None"));
        GlobalLanguage(1036);
        Observer.Observe('fr-FR: g', R.FieldCaption("First") + ' | ' + R.FieldCaption("None"));
        GlobalLanguage(3084);
        Observer.Observe('fr-CA, fr-FR: g', R.FieldCaption("First") + ' | ' + R.FieldCaption("None"));
        GlobalLanguage(Saved);
        Observer.Expect('de-DE: g', 'First C EN | None C');
        Observer.Expect('de-AT, de-DE: g', 'First C EN | None C');
        Observer.Expect('fr-FR: g', 'First C EN | None C');
        Observer.Expect('fr-CA, fr-FR: g', 'First C EN | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_EnglishFileForADroppedFile()
    // The file of the language is not read, the en-US file is: it gives the text. A text without a unit there keeps its source.
    var
        Q: Query "LOC XlfEn Flow";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(3079);
        Observer.Observe('de-AT, de-DE: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(1036);
        Observer.Observe('fr-FR: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(3084);
        Observer.Observe('fr-CA, fr-FR: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(Saved);
        Observer.Expect('de-DE: g', 'First C EN | None C');
        Observer.Expect('de-AT, de-DE: g', 'First C EN | None C');
        Observer.Expect('fr-FR: g', 'First C EN | None C');
        Observer.Expect('fr-CA, fr-FR: g', 'First C EN | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_EnglishFileForADroppedFile()
    // The file of the language is not read, the en-US file is: it gives the text. A text without a unit there keeps its source.
    var
        Q: Query "LOC XlfEn Normal";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(3079);
        Observer.Observe('de-AT, de-DE: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(1036);
        Observer.Observe('fr-FR: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(3084);
        Observer.Observe('fr-CA, fr-FR: g', Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(Saved);
        Observer.Expect('de-DE: g', 'First C EN | None C');
        Observer.Expect('de-AT, de-DE: g', 'First C EN | None C');
        Observer.Expect('fr-FR: g', 'First C EN | None C');
        Observer.Expect('fr-CA, fr-FR: g', 'First C EN | None C');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnumValue_XliffSource_EnglishFileForADroppedFile()
    // The file of the language is not read, the en-US file is: it gives the text. A text without a unit there keeps its source.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g', Format("LOC XlfEn Enum"::"First") + ' | ' + Format("LOC XlfEn Enum"::"None"));
        GlobalLanguage(3079);
        Observer.Observe('de-AT, de-DE: g', Format("LOC XlfEn Enum"::"First") + ' | ' + Format("LOC XlfEn Enum"::"None"));
        GlobalLanguage(1036);
        Observer.Observe('fr-FR: g', Format("LOC XlfEn Enum"::"First") + ' | ' + Format("LOC XlfEn Enum"::"None"));
        GlobalLanguage(3084);
        Observer.Observe('fr-CA, fr-FR: g', Format("LOC XlfEn Enum"::"First") + ' | ' + Format("LOC XlfEn Enum"::"None"));
        GlobalLanguage(Saved);
        Observer.Expect('de-DE: g', 'First E EN | None E');
        Observer.Expect('de-AT, de-DE: g', 'First E EN | None E');
        Observer.Expect('fr-FR: g', 'First E EN | None E');
        Observer.Expect('fr-CA, fr-FR: g', 'First E EN | None E');
        Observer.Verify();
    end;

    [Test]
    procedure Label_XliffSource_EnglishFileForADroppedFile()
    // The file of the language is not read, the en-US file is: it gives the text. A text without a unit there keeps its source.
    var
        L: Codeunit "LOC XlfEn Labels";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g', L.Texts());
        GlobalLanguage(3079);
        Observer.Observe('de-AT, de-DE: g', L.Texts());
        GlobalLanguage(1036);
        Observer.Observe('fr-FR: g', L.Texts());
        GlobalLanguage(3084);
        Observer.Observe('fr-CA, fr-FR: g', L.Texts());
        GlobalLanguage(Saved);
        Observer.Expect('de-DE: g', 'First L EN | None L');
        Observer.Expect('de-AT, de-DE: g', 'First L EN | None L');
        Observer.Expect('fr-FR: g', 'First L EN | None L');
        Observer.Expect('fr-CA, fr-FR: g', 'First L EN | None L');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        TDSPE: Record "LOC XlfOrd DSPE";
        TDPE: Record "LOC XlfOrd DPE";
        TDE: Record "LOC XlfOrd DE";
        TD: Record "LOC XlfOrd D";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', TDSPE.TableCaption() + ' | ' + TDPE.TableCaption() + ' | ' + TDE.TableCaption() + ' | ' + TD.TableCaption());
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', TDSPE.TableCaption() + ' | ' + TDPE.TableCaption() + ' | ' + TDE.TableCaption() + ' | ' + TD.TableCaption());
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', TDSPE.TableCaption() + ' | ' + TDPE.TableCaption() + ' | ' + TDE.TableCaption() + ' | ' + TD.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE Table S | DPE Table P | DE Table E | D Table');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE Table P | DPE Table P | DE Table E | D Table');
        Observer.Expect('de-DE: g, en-US', 'DSPE Table E | DPE Table E | DE Table E | D Table');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        R: Record "LOC XlfOrd Row";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', R.FieldCaption("DSPE") + ' | ' + R.FieldCaption("DPE") + ' | ' + R.FieldCaption("DE") + ' | ' + R.FieldCaption("D") + ' | ' + R.FieldCaption("PE") + ' | ' + R.FieldCaption("None"));
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', R.FieldCaption("DSPE") + ' | ' + R.FieldCaption("DPE") + ' | ' + R.FieldCaption("DE") + ' | ' + R.FieldCaption("D") + ' | ' + R.FieldCaption("PE") + ' | ' + R.FieldCaption("None"));
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', R.FieldCaption("DSPE") + ' | ' + R.FieldCaption("DPE") + ' | ' + R.FieldCaption("DE") + ' | ' + R.FieldCaption("D") + ' | ' + R.FieldCaption("PE") + ' | ' + R.FieldCaption("None"));
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE C S | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE C P | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('de-DE: g, en-US', 'DSPE C E | DPE C E | DE C E | D C | PE C E | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        Q: Query "LOC XlfOrd Flow";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', Q.ColumnCaption(cDSPE) + ' | ' + Q.ColumnCaption(cDPE) + ' | ' + Q.ColumnCaption(cDE) + ' | ' + Q.ColumnCaption(cD) + ' | ' + Q.ColumnCaption(cPE) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', Q.ColumnCaption(cDSPE) + ' | ' + Q.ColumnCaption(cDPE) + ' | ' + Q.ColumnCaption(cDE) + ' | ' + Q.ColumnCaption(cD) + ' | ' + Q.ColumnCaption(cPE) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', Q.ColumnCaption(cDSPE) + ' | ' + Q.ColumnCaption(cDPE) + ' | ' + Q.ColumnCaption(cDE) + ' | ' + Q.ColumnCaption(cD) + ' | ' + Q.ColumnCaption(cPE) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE C S | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE C P | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('de-DE: g, en-US', 'DSPE C E | DPE C E | DE C E | D C | PE C E | None C');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        Q: Query "LOC XlfOrd Normal";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', Q.ColumnCaption(cDSPE) + ' | ' + Q.ColumnCaption(cDPE) + ' | ' + Q.ColumnCaption(cDE) + ' | ' + Q.ColumnCaption(cD) + ' | ' + Q.ColumnCaption(cPE) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', Q.ColumnCaption(cDSPE) + ' | ' + Q.ColumnCaption(cDPE) + ' | ' + Q.ColumnCaption(cDE) + ' | ' + Q.ColumnCaption(cD) + ' | ' + Q.ColumnCaption(cPE) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', Q.ColumnCaption(cDSPE) + ' | ' + Q.ColumnCaption(cDPE) + ' | ' + Q.ColumnCaption(cDE) + ' | ' + Q.ColumnCaption(cD) + ' | ' + Q.ColumnCaption(cPE) + ' | ' + Q.ColumnCaption(cNone));
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE C S | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE C P | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('de-DE: g, en-US', 'DSPE C E | DPE C E | DE C E | D C | PE C E | None C');
        Observer.Verify();
    end;

    [Test]
    procedure Format_Option_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        R: Record "LOC XlfOrd Row";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', Format(R."O DSPE") + ' | ' + Format(R."O DPE") + ' | ' + Format(R."O DE") + ' | ' + Format(R."O D") + ' | ' + Format(R."O PE") + ' | ' + Format(R."O None"));
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', Format(R."O DSPE") + ' | ' + Format(R."O DPE") + ' | ' + Format(R."O DE") + ' | ' + Format(R."O D") + ' | ' + Format(R."O PE") + ' | ' + Format(R."O None"));
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', Format(R."O DSPE") + ' | ' + Format(R."O DPE") + ' | ' + Format(R."O DE") + ' | ' + Format(R."O D") + ' | ' + Format(R."O PE") + ' | ' + Format(R."O None"));
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE O S | DPE O P | DE O E | D O | PE O P | None O');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE O P | DPE O P | DE O E | D O | PE O P | None O');
        Observer.Expect('de-DE: g, en-US', 'DSPE O E | DPE O E | DE O E | D O | PE O E | None O');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnumValue_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', Format("LOC XlfOrd Enum"::"DSPE") + ' | ' + Format("LOC XlfOrd Enum"::"DPE") + ' | ' + Format("LOC XlfOrd Enum"::"DE") + ' | ' + Format("LOC XlfOrd Enum"::"D") + ' | ' + Format("LOC XlfOrd Enum"::"PE") + ' | ' + Format("LOC XlfOrd Enum"::"None"));
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', Format("LOC XlfOrd Enum"::"DSPE") + ' | ' + Format("LOC XlfOrd Enum"::"DPE") + ' | ' + Format("LOC XlfOrd Enum"::"DE") + ' | ' + Format("LOC XlfOrd Enum"::"D") + ' | ' + Format("LOC XlfOrd Enum"::"PE") + ' | ' + Format("LOC XlfOrd Enum"::"None"));
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', Format("LOC XlfOrd Enum"::"DSPE") + ' | ' + Format("LOC XlfOrd Enum"::"DPE") + ' | ' + Format("LOC XlfOrd Enum"::"DE") + ' | ' + Format("LOC XlfOrd Enum"::"D") + ' | ' + Format("LOC XlfOrd Enum"::"PE") + ' | ' + Format("LOC XlfOrd Enum"::"None"));
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE E S | DPE E P | DE E E | D E | PE E P | None E');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE E P | DPE E P | DE E E | D E | PE E P | None E');
        Observer.Expect('de-DE: g, en-US', 'DSPE E E | DPE E E | DE E E | D E | PE E E | None E');
        Observer.Verify();
    end;

    [Test]
    procedure Label_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        L: Codeunit "LOC XlfOrd Labels";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', L.Texts());
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', L.Texts());
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', L.Texts());
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE L S | DPE L P | DE L E | D L | PE L P | None L');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE L P | DPE L P | DE L E | D L | PE L P | None L');
        Observer.Expect('de-DE: g, en-US', 'DSPE L E | DPE L E | DE L E | D L | PE L E | None L');
        Observer.Verify();
    end;

    [Test]
    procedure PageVariableCaption_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', PageCaptions());
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', PageCaptions());
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', PageCaptions());
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE Page S | DPE Page P | DE Page E | D Page');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE Page P | DPE Page P | DE Page E | D Page');
        Observer.Expect('de-DE: g, en-US', 'DSPE Page E | DPE Page E | DE Page E | D Page');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageCaption_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        PDSPE: TestPage "LOC XlfOrd DSPE";
        PDPE: TestPage "LOC XlfOrd DPE";
        PDE: TestPage "LOC XlfOrd DE";
        PD: TestPage "LOC XlfOrd D";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        PDSPE.OpenView();
        PDPE.OpenView();
        PDE.OpenView();
        PD.OpenView();
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', PDSPE.Caption() + ' | ' + PDPE.Caption() + ' | ' + PDE.Caption() + ' | ' + PD.Caption());
        PDSPE.Close();
        PDPE.Close();
        PDE.Close();
        PD.Close();
        GlobalLanguage(2064);
        PDSPE.OpenView();
        PDPE.OpenView();
        PDE.OpenView();
        PD.OpenView();
        Observer.Observe('it-CH: g, it-IT, en-US', PDSPE.Caption() + ' | ' + PDPE.Caption() + ' | ' + PDE.Caption() + ' | ' + PD.Caption());
        PDSPE.Close();
        PDPE.Close();
        PDE.Close();
        PD.Close();
        GlobalLanguage(1031);
        PDSPE.OpenView();
        PDPE.OpenView();
        PDE.OpenView();
        PD.OpenView();
        Observer.Observe('de-DE: g, en-US', PDSPE.Caption() + ' | ' + PDPE.Caption() + ' | ' + PDE.Caption() + ' | ' + PD.Caption());
        PDSPE.Close();
        PDPE.Close();
        PDE.Close();
        PD.Close();
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE Page S | DPE Page P | DE Page E | D Page');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE Page P | DPE Page P | DE Page E | D Page');
        Observer.Expect('de-DE: g, en-US', 'DSPE Page E | DPE Page E | DE Page E | D Page');
        Observer.Verify();
    end;

    [Test]
    procedure ControlCaption_Own_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        P: TestPage "LOC XlfOrd Card";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        P.OpenView();
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', P."Own DSPE".Caption() + ' | ' + P."Own DPE".Caption() + ' | ' + P."Own DE".Caption() + ' | ' + P."Own D".Caption() + ' | ' + P."Own PE".Caption() + ' | ' + P."Own None".Caption());
        P.Close();
        GlobalLanguage(2064);
        P.OpenView();
        Observer.Observe('it-CH: g, it-IT, en-US', P."Own DSPE".Caption() + ' | ' + P."Own DPE".Caption() + ' | ' + P."Own DE".Caption() + ' | ' + P."Own D".Caption() + ' | ' + P."Own PE".Caption() + ' | ' + P."Own None".Caption());
        P.Close();
        GlobalLanguage(1031);
        P.OpenView();
        Observer.Observe('de-DE: g, en-US', P."Own DSPE".Caption() + ' | ' + P."Own DPE".Caption() + ' | ' + P."Own DE".Caption() + ' | ' + P."Own D".Caption() + ' | ' + P."Own PE".Caption() + ' | ' + P."Own None".Caption());
        P.Close();
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE Control S | DPE Control P | DE Control E | D Control | PE Control P | None Control');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE Control P | DPE Control P | DE Control E | D Control | PE Control P | None Control');
        Observer.Expect('de-DE: g, en-US', 'DSPE Control E | DPE Control E | DE Control E | D Control | PE Control E | None Control');
        Observer.Verify();
    end;

    [Test]
    procedure ControlCaption_BoundField_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        P: TestPage "LOC XlfOrd Card";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        P.OpenView();
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', P."Bound DSPE".Caption() + ' | ' + P."Bound DPE".Caption() + ' | ' + P."Bound DE".Caption() + ' | ' + P."Bound D".Caption() + ' | ' + P."Bound PE".Caption() + ' | ' + P."Bound None".Caption());
        P.Close();
        GlobalLanguage(2064);
        P.OpenView();
        Observer.Observe('it-CH: g, it-IT, en-US', P."Bound DSPE".Caption() + ' | ' + P."Bound DPE".Caption() + ' | ' + P."Bound DE".Caption() + ' | ' + P."Bound D".Caption() + ' | ' + P."Bound PE".Caption() + ' | ' + P."Bound None".Caption());
        P.Close();
        GlobalLanguage(1031);
        P.OpenView();
        Observer.Observe('de-DE: g, en-US', P."Bound DSPE".Caption() + ' | ' + P."Bound DPE".Caption() + ' | ' + P."Bound DE".Caption() + ' | ' + P."Bound D".Caption() + ' | ' + P."Bound PE".Caption() + ' | ' + P."Bound None".Caption());
        P.Close();
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE C S | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE C P | DPE C P | DE C E | D C | PE C P | None C');
        Observer.Expect('de-DE: g, en-US', 'DSPE C E | DPE C E | DE C E | D C | PE C E | None C');
        Observer.Verify();
    end;

    [Test]
    procedure PartCaption_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        P: TestPage "LOC XlfOrd Card";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        P.OpenView();
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', P."Part DSPE".Caption() + ' | ' + P."Part DPE".Caption() + ' | ' + P."Part DE".Caption() + ' | ' + P."Part D".Caption());
        P.Close();
        GlobalLanguage(2064);
        P.OpenView();
        Observer.Observe('it-CH: g, it-IT, en-US', P."Part DSPE".Caption() + ' | ' + P."Part DPE".Caption() + ' | ' + P."Part DE".Caption() + ' | ' + P."Part D".Caption());
        P.Close();
        GlobalLanguage(1031);
        P.OpenView();
        Observer.Observe('de-DE: g, en-US', P."Part DSPE".Caption() + ' | ' + P."Part DPE".Caption() + ' | ' + P."Part DE".Caption() + ' | ' + P."Part D".Caption());
        P.Close();
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE Part S | DPE Part P | DE Part E | D Part');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE Part P | DPE Part P | DE Part E | D Part');
        Observer.Expect('de-DE: g, en-US', 'DSPE Part E | DPE Part E | DE Part E | D Part');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_ExtensionField_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        R: Record "LOC XlfOrd Row";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', R.FieldCaption("X DSPE") + ' | ' + R.FieldCaption("X DPE") + ' | ' + R.FieldCaption("X DE") + ' | ' + R.FieldCaption("X D") + ' | ' + R.FieldCaption("X PE") + ' | ' + R.FieldCaption("X None"));
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', R.FieldCaption("X DSPE") + ' | ' + R.FieldCaption("X DPE") + ' | ' + R.FieldCaption("X DE") + ' | ' + R.FieldCaption("X D") + ' | ' + R.FieldCaption("X PE") + ' | ' + R.FieldCaption("X None"));
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', R.FieldCaption("X DSPE") + ' | ' + R.FieldCaption("X DPE") + ' | ' + R.FieldCaption("X DE") + ' | ' + R.FieldCaption("X D") + ' | ' + R.FieldCaption("X PE") + ' | ' + R.FieldCaption("X None"));
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE XC S | DPE XC P | DE XC E | D XC | PE XC P | None XC');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE XC P | DPE XC P | DE XC E | D XC | PE XC P | None XC');
        Observer.Expect('de-DE: g, en-US', 'DSPE XC E | DPE XC E | DE XC E | D XC | PE XC E | None XC');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnumValue_ExtensionValue_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', Format("LOC XlfOrd Enum"::"X DSPE") + ' | ' + Format("LOC XlfOrd Enum"::"X DPE") + ' | ' + Format("LOC XlfOrd Enum"::"X DE") + ' | ' + Format("LOC XlfOrd Enum"::"X D") + ' | ' + Format("LOC XlfOrd Enum"::"X PE") + ' | ' + Format("LOC XlfOrd Enum"::"X None"));
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', Format("LOC XlfOrd Enum"::"X DSPE") + ' | ' + Format("LOC XlfOrd Enum"::"X DPE") + ' | ' + Format("LOC XlfOrd Enum"::"X DE") + ' | ' + Format("LOC XlfOrd Enum"::"X D") + ' | ' + Format("LOC XlfOrd Enum"::"X PE") + ' | ' + Format("LOC XlfOrd Enum"::"X None"));
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', Format("LOC XlfOrd Enum"::"X DSPE") + ' | ' + Format("LOC XlfOrd Enum"::"X DPE") + ' | ' + Format("LOC XlfOrd Enum"::"X DE") + ' | ' + Format("LOC XlfOrd Enum"::"X D") + ' | ' + Format("LOC XlfOrd Enum"::"X PE") + ' | ' + Format("LOC XlfOrd Enum"::"X None"));
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DSPE XE S | DPE XE P | DE XE E | D XE | PE XE P | None XE');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DSPE XE P | DPE XE P | DE XE E | D XE | PE XE P | None XE');
        Observer.Expect('de-DE: g, en-US', 'DSPE XE E | DPE XE E | DE XE E | D XE | PE XE E | None XE');
        Observer.Verify();
    end;

    [Test]
    procedure PageVariableCaption_Extension_XliffSource_FallbackOrder()
    // Each text comes from the first of these files that has a unit for it: a second file of the language, the file of the primary language, en-US.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(2067);
        Observer.Observe('nl-BE: g, nl-BE, nl-NL, en-US', ExtensionPageCaptions());
        GlobalLanguage(2064);
        Observer.Observe('it-CH: g, it-IT, en-US', ExtensionPageCaptions());
        GlobalLanguage(1031);
        Observer.Observe('de-DE: g, en-US', ExtensionPageCaptions());
        GlobalLanguage(Saved);
        Observer.Expect('nl-BE: g, nl-BE, nl-NL, en-US', 'DPE XPage P | D XPage');
        Observer.Expect('it-CH: g, it-IT, en-US', 'DPE XPage P | D XPage');
        Observer.Expect('de-DE: g, en-US', 'DPE XPage E | D XPage');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_RepeatedUnit()
    // Two units with one id: BC passes over a unit without a `translate` attribute, whichever comes first and whether or not it has a target.
    var
        R: Record "LOC XlfOrd Row";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1053);
        Observer.Observe('yes with target, none', R.FieldCaption(Repeated));
        GlobalLanguage(1044);
        Observer.Observe('none, yes with target', R.FieldCaption(Repeated));
        GlobalLanguage(1035);
        Observer.Observe('none with target, yes with target', R.FieldCaption(Repeated));
        GlobalLanguage(1029);
        Observer.Observe('yes with target, none with target', R.FieldCaption(Repeated));
        GlobalLanguage(1049);
        Observer.Observe('none with target, yes', R.FieldCaption(Repeated));
        GlobalLanguage(1055);
        Observer.Observe('none with target, none with target', R.FieldCaption(Repeated));
        GlobalLanguage(1045);
        Observer.Observe('dropped file: yes with target, none', R.FieldCaption(Repeated));
        GlobalLanguage(1038);
        Observer.Observe('dropped file: none, yes with target', R.FieldCaption(Repeated));
        GlobalLanguage(2064);
        Observer.Observe('dropped file, it-IT: yes with target, none', R.FieldCaption(Repeated));
        GlobalLanguage(2067);
        Observer.Observe('dropped file, nl-NL: none, yes with target', R.FieldCaption(Repeated));
        GlobalLanguage(Saved);
        Observer.Expect('yes with target, none', 'Repeated C 1');
        Observer.Expect('none, yes with target', 'Repeated C 2');
        Observer.Expect('none with target, yes with target', 'Repeated C 2');
        Observer.Expect('yes with target, none with target', 'Repeated C 1');
        Observer.Expect('none with target, yes', 'Repeated C');
        Observer.Expect('none with target, none with target', 'Repeated C');
        Observer.Expect('dropped file: yes with target, none', 'Repeated C');
        Observer.Expect('dropped file: none, yes with target', 'Repeated C');
        Observer.Expect('dropped file, it-IT: yes with target, none', 'Repeated C P');
        Observer.Expect('dropped file, nl-NL: none, yes with target', 'Repeated C P');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_FlowField_XliffSource_RepeatedUnit()
    // Two units with one id: BC passes over a unit without a `translate` attribute, whichever comes first and whether or not it has a target.
    var
        Q: Query "LOC XlfOrd Flow";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1053);
        Observer.Observe('yes with target, none', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1044);
        Observer.Observe('none, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1035);
        Observer.Observe('none with target, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1029);
        Observer.Observe('yes with target, none with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1049);
        Observer.Observe('none with target, yes', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1055);
        Observer.Observe('none with target, none with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1045);
        Observer.Observe('dropped file: yes with target, none', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1038);
        Observer.Observe('dropped file: none, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(2064);
        Observer.Observe('dropped file, it-IT: yes with target, none', Q.ColumnCaption(cRepeated));
        GlobalLanguage(2067);
        Observer.Observe('dropped file, nl-NL: none, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(Saved);
        Observer.Expect('yes with target, none', 'Repeated C 1');
        Observer.Expect('none, yes with target', 'Repeated C 2');
        Observer.Expect('none with target, yes with target', 'Repeated C 2');
        Observer.Expect('yes with target, none with target', 'Repeated C 1');
        Observer.Expect('none with target, yes', 'Repeated C');
        Observer.Expect('none with target, none with target', 'Repeated C');
        Observer.Expect('dropped file: yes with target, none', 'Repeated C');
        Observer.Expect('dropped file: none, yes with target', 'Repeated C');
        Observer.Expect('dropped file, it-IT: yes with target, none', 'Repeated C P');
        Observer.Expect('dropped file, nl-NL: none, yes with target', 'Repeated C P');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnCaption_NormalField_XliffSource_RepeatedUnit()
    // Two units with one id: BC passes over a unit without a `translate` attribute, whichever comes first and whether or not it has a target.
    var
        Q: Query "LOC XlfOrd Normal";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1053);
        Observer.Observe('yes with target, none', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1044);
        Observer.Observe('none, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1035);
        Observer.Observe('none with target, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1029);
        Observer.Observe('yes with target, none with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1049);
        Observer.Observe('none with target, yes', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1055);
        Observer.Observe('none with target, none with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1045);
        Observer.Observe('dropped file: yes with target, none', Q.ColumnCaption(cRepeated));
        GlobalLanguage(1038);
        Observer.Observe('dropped file: none, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(2064);
        Observer.Observe('dropped file, it-IT: yes with target, none', Q.ColumnCaption(cRepeated));
        GlobalLanguage(2067);
        Observer.Observe('dropped file, nl-NL: none, yes with target', Q.ColumnCaption(cRepeated));
        GlobalLanguage(Saved);
        Observer.Expect('yes with target, none', 'Repeated C 1');
        Observer.Expect('none, yes with target', 'Repeated C 2');
        Observer.Expect('none with target, yes with target', 'Repeated C 2');
        Observer.Expect('yes with target, none with target', 'Repeated C 1');
        Observer.Expect('none with target, yes', 'Repeated C');
        Observer.Expect('none with target, none with target', 'Repeated C');
        Observer.Expect('dropped file: yes with target, none', 'Repeated C');
        Observer.Expect('dropped file: none, yes with target', 'Repeated C');
        Observer.Expect('dropped file, it-IT: yes with target, none', 'Repeated C P');
        Observer.Expect('dropped file, nl-NL: none, yes with target', 'Repeated C P');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnumValue_XliffSource_RepeatedUnit()
    // Two units with one id: BC passes over a unit without a `translate` attribute, whichever comes first and whether or not it has a target.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1053);
        Observer.Observe('yes with target, none', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(1044);
        Observer.Observe('none, yes with target', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(1035);
        Observer.Observe('none with target, yes with target', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(1029);
        Observer.Observe('yes with target, none with target', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(1049);
        Observer.Observe('none with target, yes', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(1055);
        Observer.Observe('none with target, none with target', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(1045);
        Observer.Observe('dropped file: yes with target, none', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(1038);
        Observer.Observe('dropped file: none, yes with target', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(2064);
        Observer.Observe('dropped file, it-IT: yes with target, none', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(2067);
        Observer.Observe('dropped file, nl-NL: none, yes with target', Format("LOC XlfOrd Enum"::Repeated));
        GlobalLanguage(Saved);
        Observer.Expect('yes with target, none', 'Repeated E 1');
        Observer.Expect('none, yes with target', 'Repeated E 2');
        Observer.Expect('none with target, yes with target', 'Repeated E 2');
        Observer.Expect('yes with target, none with target', 'Repeated E 1');
        Observer.Expect('none with target, yes', 'Repeated E');
        Observer.Expect('none with target, none with target', 'Repeated E');
        Observer.Expect('dropped file: yes with target, none', 'Repeated E');
        Observer.Expect('dropped file: none, yes with target', 'Repeated E');
        Observer.Expect('dropped file, it-IT: yes with target, none', 'Repeated E P');
        Observer.Expect('dropped file, nl-NL: none, yes with target', 'Repeated E P');
        Observer.Verify();
    end;

    [Test]
    procedure Label_XliffSource_RepeatedUnit()
    // Two units with one id: BC passes over a unit without a `translate` attribute, whichever comes first and whether or not it has a target.
    var
        L: Codeunit "LOC XlfOrd Labels";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1053);
        Observer.Observe('yes with target, none', L.Repeated());
        GlobalLanguage(1044);
        Observer.Observe('none, yes with target', L.Repeated());
        GlobalLanguage(1035);
        Observer.Observe('none with target, yes with target', L.Repeated());
        GlobalLanguage(1029);
        Observer.Observe('yes with target, none with target', L.Repeated());
        GlobalLanguage(1049);
        Observer.Observe('none with target, yes', L.Repeated());
        GlobalLanguage(1055);
        Observer.Observe('none with target, none with target', L.Repeated());
        GlobalLanguage(1045);
        Observer.Observe('dropped file: yes with target, none', L.Repeated());
        GlobalLanguage(1038);
        Observer.Observe('dropped file: none, yes with target', L.Repeated());
        GlobalLanguage(2064);
        Observer.Observe('dropped file, it-IT: yes with target, none', L.Repeated());
        GlobalLanguage(2067);
        Observer.Observe('dropped file, nl-NL: none, yes with target', L.Repeated());
        GlobalLanguage(Saved);
        Observer.Expect('yes with target, none', 'Repeated L 1');
        Observer.Expect('none, yes with target', 'Repeated L 2');
        Observer.Expect('none with target, yes with target', 'Repeated L 2');
        Observer.Expect('yes with target, none with target', 'Repeated L 1');
        Observer.Expect('none with target, yes', 'Repeated L');
        Observer.Expect('none with target, none with target', 'Repeated L');
        Observer.Expect('dropped file: yes with target, none', 'Repeated L');
        Observer.Expect('dropped file: none, yes with target', 'Repeated L');
        Observer.Expect('dropped file, it-IT: yes with target, none', 'Repeated L P');
        Observer.Expect('dropped file, nl-NL: none, yes with target', 'Repeated L P');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_XliffSource_OrdinaryUnitBesideRepeatedOnes()
    // CLAIM: BC reads the ru-RU and the tr-TR file of the RepeatedUnit tests: an ordinary unit in each gives its target.
    var
        R: Record "LOC XlfOrd Row";
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('en-US', R.FieldCaption(Ordinary));
        GlobalLanguage(1049);
        Observer.Observe('ru-RU', R.FieldCaption(Ordinary));
        GlobalLanguage(1055);
        Observer.Observe('tr-TR', R.FieldCaption(Ordinary));
        GlobalLanguage(Saved);
        Observer.Expect('en-US', 'Ordinary C');
        Observer.Expect('ru-RU', 'Ordinary C RU');
        Observer.Expect('tr-TR', 'Ordinary C TR');
        Observer.Verify();
    end;

    local procedure FieldCaptions(Language: Integer) Captions: Text
    var
        R: Record "LOC XlfSrc Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(Language);
        Captions := R.FieldCaption("First") + ' | ' + R.FieldCaption("Odd") + ' | ' + R.FieldCaption("Last") + ' | ' + R.FieldCaption("None");
        GlobalLanguage(Saved);
    end;

    local procedure FlowCaptions(Language: Integer) Captions: Text
    var
        Q: Query "LOC XlfSrc Flow";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(Language);
        Captions := Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cOdd) + ' | ' + Q.ColumnCaption(cLast) + ' | ' + Q.ColumnCaption(cNone);
        GlobalLanguage(Saved);
    end;

    local procedure NormalCaptions(Language: Integer) Captions: Text
    var
        Q: Query "LOC XlfSrc Normal";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(Language);
        Captions := Q.ColumnCaption(cFirst) + ' | ' + Q.ColumnCaption(cOdd) + ' | ' + Q.ColumnCaption(cLast) + ' | ' + Q.ColumnCaption(cNone);
        GlobalLanguage(Saved);
    end;

    local procedure PageCaptions(): Text
    // The page variables are local because one keeps the caption that it gave first, also in another language.
    var
        PDSPE: Page "LOC XlfOrd DSPE";
        PDPE: Page "LOC XlfOrd DPE";
        PDE: Page "LOC XlfOrd DE";
        PD: Page "LOC XlfOrd D";
    begin
        exit(PDSPE.Caption() + ' | ' + PDPE.Caption() + ' | ' + PDE.Caption() + ' | ' + PD.Caption());
    end;

    local procedure ExtensionPageCaptions(): Text
    // The page variables are local because one keeps the caption that it gave first, also in another language.
    var
        PDPE: Page "LOC XlfOrd Ext DPE";
        PD: Page "LOC XlfOrd Ext D";
    begin
        exit(PDPE.Caption() + ' | ' + PD.Caption());
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;
}
