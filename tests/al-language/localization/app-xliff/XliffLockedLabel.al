// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-working-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); the objects 65021 of tests/al-language-xapp-xliff-both, which ships a de-DE, a
//   de-AT, an sv-SE, an sv-FI and an en-US file.
// Area: a Label declared Locked = true that a translation file has a unit for all the same (the compiler writes none into the generated
//   file). It reads the unit as its unlocked twin does: which file answers, which unit counts, the forms of the declaration, the kinds of
//   object that declare it, and the uses of its value.
// Related: XliffSiblingCulture.al (unlocked Labels and captions beside more than one German file), XliffUnitState.al (states).
codeunit 69905 "LT XS Locked Label Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LockedLabel_German_ReadsTheUnitThatCounts()
    // CLAIM: under GlobalLanguage 1031 a Locked Label gives the text of the de-DE file, else the en-US file, else its own; a unit with an outdated source, translate="no", no translate attribute or an empty target does not count, and a state does not matter
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('locked', Labels.ReadLocked());
        GlobalLanguage(1033);
        Observer.Expect('locked', 'DE Every|DE DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|DE State|S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_GermanAustria_ReadsTheUnitThatCounts()
    // CLAIM: under GlobalLanguage 3079 a Locked Label gives the text of the de-AT file, else the de-DE file, else the en-US file, else its own; a unit with an outdated source, translate="no", no translate attribute or an empty target does not count, and a state does not matter
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(3079);
        Observer.Observe('locked', Labels.ReadLocked());
        GlobalLanguage(1033);
        Observer.Expect('locked', 'AT Every|DE DeOnly|AT AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|DE State|S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_French_ReadsTheUnitThatCounts()
    // CLAIM: under GlobalLanguage 1036 a Locked Label gives the text of the en-US file, the app has no French file, else its own; a unit with an outdated source, translate="no", no translate attribute or an empty target does not count, and a state does not matter
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(1036);
        Observer.Observe('locked', Labels.ReadLocked());
        GlobalLanguage(1033);
        Observer.Expect('locked', 'US Every|S DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|S State|S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_SwedishFinland_ReadsTheUnitThatCounts()
    // CLAIM: under GlobalLanguage 2077 a Locked Label gives the text of the sv-FI file, else the sv-SE file, else the en-US file, else its own; a unit with an outdated source, translate="no", no translate attribute or an empty target does not count, and a state does not matter
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(2077);
        Observer.Observe('locked', Labels.ReadLocked());
        GlobalLanguage(1033);
        Observer.Expect('locked', 'FI Every|S DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|S State|S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_English_ReadsTheUnitThatCounts()
    // CLAIM: under GlobalLanguage 1033 a Locked Label gives the text of the en-US file, else its own; a unit with an outdated source, translate="no", no translate attribute or an empty target does not count, and a state does not matter
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(1033);
        Observer.Observe('locked', Labels.ReadLocked());
        GlobalLanguage(1033);
        Observer.Expect('locked', 'US Every|S DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|S State|S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure UnlockedTwin_EveryLanguage_GivesTheSameTexts()
    // CLAIM: the unlocked Labels with the same units give the same texts as the Locked ones under 1031, 3079, 1036, 2077 and 1033
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('1031', Labels.ReadFree());
        GlobalLanguage(3079);
        Observer.Observe('3079', Labels.ReadFree());
        GlobalLanguage(1036);
        Observer.Observe('1036', Labels.ReadFree());
        GlobalLanguage(2077);
        Observer.Observe('2077', Labels.ReadFree());
        GlobalLanguage(1033);
        Observer.Observe('1033', Labels.ReadFree());
        GlobalLanguage(1033);
        Observer.Expect('1031', 'DE Every|DE DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|DE State|S NoUnit');
        Observer.Expect('3079', 'AT Every|DE DeOnly|AT AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|DE State|S NoUnit');
        Observer.Expect('1036', 'US Every|S DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|S State|S NoUnit');
        Observer.Expect('2077', 'FI Every|S DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|S State|S NoUnit');
        Observer.Expect('1033', 'US Every|S DeOnly|S AtOnly|US UsOnly|US Old|S NotTr|S NoAttr|S NoText|S State|S NoUnit');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_DeclarationForms_MaxLengthCutsTheTranslation()
    // CLAIM: Comment and MaxLength on either side of Locked change nothing, Locked = false is an unlocked Label, and MaxLength cuts the translated text
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('forms', Labels.ReadForms());
        GlobalLanguage(1033);
        Observer.Expect('forms', 'DE CommentFirst|DE CommentLast|DE LengthFirst|DE LengthLas|DE NotLocked');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_GlobalAndLocalOfEveryObjectKind_ReadTheUnit()
    // CLAIM: a global and a local Locked Label of a table, page, report, XMLport and of an extension of a table, page and report read the de-DE unit under 1031
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS Both Locale Row";
        LocalePage: Page "LT XS Both Locale Page";
        LocaleReport: Report "LT XS Both Locale Report";
        LocalePort: XmlPort "LT XS Both Locale Port";
    begin
        GlobalLanguage(1031);
        Observer.Observe('table', Row.ReadPlace());
        Observer.Observe('page', LocalePage.ReadPlace());
        Observer.Observe('report', LocaleReport.ReadPlace());
        Observer.Observe('xmlport', LocalePort.ReadPlace());
        Observer.Observe('tableextension', Row.ExtReadPlace());
        Observer.Observe('pageextension', LocalePage.ExtReadPlace());
        Observer.Observe('reportextension', LocaleReport.ExtReadPlace());
        GlobalLanguage(1033);
        Observer.Expect('table', 'DE table global|DE table local');
        Observer.Expect('page', 'DE page global|DE page local');
        Observer.Expect('report', 'DE report global|DE report local');
        Observer.Expect('xmlport', 'DE xmlport global|DE xmlport local');
        Observer.Expect('tableextension', 'DE Exttableextension global|DE Exttableextension local');
        Observer.Expect('pageextension', 'DE Extpageextension global|DE Extpageextension local');
        Observer.Expect('reportextension', 'DE Extreportextension global|DE Extreportextension local');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_OfOnRun_ReadsTheUnit()
    // CLAIM: a Locked Label of the OnRun trigger of a codeunit reads the de-DE unit under 1031
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(1031);
        Labels.Run();
        Observer.Observe('OnRun', Labels.ReadOnRun());
        GlobalLanguage(1033);
        Observer.Expect('OnRun', 'DE OnRun');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_OfAFieldTrigger_ReadsTheUnit()
    // CLAIM: a Locked Label of the OnValidate trigger of a table field reads the de-DE unit under 1031; the id of that unit names the field too
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XS Both Locale Row";
    begin
        GlobalLanguage(1031);
        Row.Validate(Checked, 'x');
        Observer.Observe('OnValidate', Row.Checked);
        GlobalLanguage(1033);
        Observer.Expect('OnValidate', 'DE Validate');
        Observer.Verify();
    end;

    [Test]
    procedure LockedLabel_EveryUse_TakesTheTranslatedText()
    // CLAIM: under 1031 every use of a Locked Label takes the de-DE text: assignment to Text and Code, argument, Variant, Format, StrLen, concatenation, StrSubstNo, comparison, case, Error, ErrorInfo, a field, a filter, a list, an array, Json and the value of a procedure
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LT XS Both Locked Labels";
    begin
        GlobalLanguage(1031);
        Observer.Observe('Assign', Labels.ReadUse('Assign'));
        Observer.Observe('Code', Labels.ReadUse('Code'));
        Observer.Observe('Argument', Labels.ReadUse('Argument'));
        Observer.Observe('Variant', Labels.ReadUse('Variant'));
        Observer.Observe('Format', Labels.ReadUse('Format'));
        Observer.Observe('StrLen', Labels.ReadUse('StrLen'));
        Observer.Observe('Concat', Labels.ReadUse('Concat'));
        Observer.Observe('AddAssign', Labels.ReadUse('AddAssign'));
        Observer.Observe('StrSubstNo', Labels.ReadUse('StrSubstNo'));
        Observer.Observe('Equal', Labels.ReadUse('Equal'));
        Observer.Observe('Case', Labels.ReadUse('Case'));
        Observer.Observe('Error', Labels.ReadUse('Error'));
        Observer.Observe('ErrorInfo', Labels.ReadUse('ErrorInfo'));
        Observer.Observe('Field', Labels.ReadUse('Field'));
        Observer.Observe('Validate', Labels.ReadUse('Validate'));
        Observer.Observe('Filter', Labels.ReadUse('Filter'));
        Observer.Observe('List', Labels.ReadUse('List'));
        Observer.Observe('Array', Labels.ReadUse('Array'));
        Observer.Observe('Json', Labels.ReadUse('Json'));
        Observer.Observe('Exit', Labels.ReadUse('Exit'));
        GlobalLanguage(1033);
        Observer.Expect('Assign', 'DE Use');
        Observer.Expect('Code', 'DE USE');
        Observer.Expect('Argument', 'DE Use');
        Observer.Expect('Variant', 'DE Use');
        Observer.Expect('Format', 'DE Use');
        Observer.Expect('StrLen', '8');
        Observer.Expect('Concat', '<DE Use>');
        Observer.Expect('AddAssign', '<DE Use');
        Observer.Expect('StrSubstNo', 'DE Use<DE Use>');
        Observer.Expect('Equal', 'false');
        Observer.Expect('Case', 'other');
        Observer.Expect('Error', 'DE Use');
        Observer.Expect('ErrorInfo', 'DE Use');
        Observer.Expect('Field', 'DE Use');
        Observer.Expect('Validate', 'DE Use');
        Observer.Expect('Filter', 'DE Use');
        Observer.Expect('List', 'DE Use');
        Observer.Expect('Array', 'DE Use');
        Observer.Expect('Json', '{"a":"DE Use"}');
        Observer.Expect('Exit', 'DE Use');
        Observer.Verify();
    end;
}
