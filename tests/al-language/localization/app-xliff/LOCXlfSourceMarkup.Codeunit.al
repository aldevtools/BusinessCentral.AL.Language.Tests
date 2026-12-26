// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup (60019); tables 62032 and 62033, queries 62034 and 62035 and the translation files of
//   AL Language XApp D (LocXlfSourceMarkupXd.al); objects 62039 to 62044 and the translation files of AL Language Twin Alpha
//   (LocXlfEnglishFallback.al). Two apps that the main test app depends on and that no other test reads captions of.
// Area: what may stand inside the `<source>` of a unit of a translation file, by element, place and reader. Each language has a file
//   with one form. Every file has a unit for `First`, and most also for `Odd` and `Last`. `None` has one in the de-CH file and in the first
//   da-DK file, whose target must never show, and none elsewhere.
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
    // A file of the language for another region does not count, whether or not the file of the language itself is read.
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
    // A file of the language for another region does not count, whether or not the file of the language itself is read.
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
    // A file of the language for another region does not count, whether or not the file of the language itself is read.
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

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;
}
