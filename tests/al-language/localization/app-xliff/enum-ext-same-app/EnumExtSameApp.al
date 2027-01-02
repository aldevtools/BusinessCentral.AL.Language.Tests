// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160); enums 75850, 75852, 75854, 75856 and their enum extensions 75851, 75853, 75855, 75857, all in
//   this app, with units in Translations/AL Language Coverage Tests.nl-NL.xlf (unit ids as the AL compiler 30.0.43.45776-beta writes them).
// Probe (al-runner PR 10263, review round 1, H1; issue 6924): captions of an enum extended in the enum's OWN app, when the app ships an
//   nl-NL file. A unit can name an extension value two ways: "EnumExtension <extension> - EnumValue <value>" (the id the compiler writes
//   when the extension is in another app, see tests/al-language-onprem/localization/enum-ext-xliff/RxXlStatusExtTests.al), or
//   "Enum <enum> - EnumValue <value>" (the id the compiler writes when the extension is in the enum's own app).
//   Enum A: base values with Enum units; extension values with an EnumExtension unit (Extra), an Enum unit (Merged), no unit (ExtPlain),
//     both units with different targets (Both).
//   Enum B: base values without Caption and no Enum unit at all; extension value Extra with an EnumExtension unit.
//   Enum C: base values without Caption; the only Enum unit is the one of extension value Merged; Extra has an EnumExtension unit.
//   Enum D: base values with a Caption but no unit; Extra has an EnumExtension unit.
//   Reads: Format of each value and Evaluate of the targets, the source captions, the names and an ordinal, under GlobalLanguage 1043
//   (nl-NL), 2067 (nl-BE, no file of its own) and 1033.
// Facts (local BC on Linux 27.5, 28.5 and 29.0, the CI setup; the same on each): under 1043 and 2067 BC reads the
//   "Enum <enum> - EnumValue <value>" unit of an extension value of the same app (Merged: 'Merged EnumNL') and IGNORES the
//   "EnumExtension <extension> - EnumValue <value>" unit (Extra keeps 'Extra EN'; Both shows the Enum unit's 'Both EnumNL'). This holds
//   with Enum units for the base values (A), with no Enum unit at all (B, D) and with only the extension value's Enum unit (C). Base
//   values: an Enum unit gives its target, no unit gives the caption, no Caption gives the value name. Evaluate accepts exactly the shown
//   text (translated target or kept English caption), the value name and the ordinal; the ignored EnumExtension target and the English
//   caption of a translated value fail and leave the variable unchanged. Under 1033 every value shows its English caption.
// local object: the enums, their extensions and their translation units are what the tests check (ids 75850-75858 free on master
//   and in every open pull request on 2026-12-04).
// BC versions: 27 - 29

enum 75850 "LT SameApp Enum A"
{
    Extensible = true;

    value(0; Draft) { Caption = 'Draft EN'; }
    value(1; Ready) { Caption = 'Ready EN'; }
    value(2; Plain) { Caption = 'Plain EN'; }
}

enumextension 75851 "LT SameApp Enum A Ext" extends "LT SameApp Enum A"
{
    value(10; Extra) { Caption = 'Extra EN'; }
    value(11; Merged) { Caption = 'Merged EN'; }
    value(12; ExtPlain) { Caption = 'ExtPlain EN'; }
    value(13; Both) { Caption = 'Both EN'; }
}

enum 75852 "LT SameApp Enum B"
{
    Extensible = true;

    value(0; Draft) { }
    value(1; Ready) { }
}

enumextension 75853 "LT SameApp Enum B Ext" extends "LT SameApp Enum B"
{
    value(10; Extra) { Caption = 'Extra EN'; }
    value(11; ExtPlain) { Caption = 'ExtPlain EN'; }
}

enum 75854 "LT SameApp Enum C"
{
    Extensible = true;

    value(0; Draft) { }
    value(1; Ready) { }
}

enumextension 75855 "LT SameApp Enum C Ext" extends "LT SameApp Enum C"
{
    value(10; Merged) { Caption = 'Merged EN'; }
    value(11; Extra) { Caption = 'Extra EN'; }
}

enum 75856 "LT SameApp Enum D"
{
    Extensible = true;

    value(0; Draft) { Caption = 'Draft EN'; }
    value(1; Ready) { Caption = 'Ready EN'; }
}

enumextension 75857 "LT SameApp Enum D Ext" extends "LT SameApp Enum D"
{
    value(10; Extra) { Caption = 'Extra EN'; }
    value(11; ExtPlain) { Caption = 'ExtPlain EN'; }
}

codeunit 75858 "LT SameApp EnumExt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure FormatA(var Observer: Codeunit "Probe Observer"; Language: Integer)
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(Language);
        Observer.Observe('A Draft (base, Enum unit)', Format(Enum::"LT SameApp Enum A"::Draft));
        Observer.Observe('A Ready (base, Enum unit)', Format(Enum::"LT SameApp Enum A"::Ready));
        Observer.Observe('A Plain (base, no unit)', Format(Enum::"LT SameApp Enum A"::Plain));
        Observer.Observe('A Extra (extension, EnumExtension unit)', Format(Enum::"LT SameApp Enum A"::Extra));
        Observer.Observe('A Merged (extension, Enum unit)', Format(Enum::"LT SameApp Enum A"::Merged));
        Observer.Observe('A ExtPlain (extension, no unit)', Format(Enum::"LT SameApp Enum A"::ExtPlain));
        Observer.Observe('A Both (extension, both units)', Format(Enum::"LT SameApp Enum A"::Both));
        GlobalLanguage(Saved);
    end;

    local procedure FormatBCD(var Observer: Codeunit "Probe Observer"; Language: Integer)
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(Language);
        Observer.Observe('B Draft (base, no caption)', Format(Enum::"LT SameApp Enum B"::Draft));
        Observer.Observe('B Extra (extension, EnumExtension unit)', Format(Enum::"LT SameApp Enum B"::Extra));
        Observer.Observe('B ExtPlain (extension, no unit)', Format(Enum::"LT SameApp Enum B"::ExtPlain));
        Observer.Observe('C Draft (base, no caption)', Format(Enum::"LT SameApp Enum C"::Draft));
        Observer.Observe('C Merged (extension, Enum unit)', Format(Enum::"LT SameApp Enum C"::Merged));
        Observer.Observe('C Extra (extension, EnumExtension unit)', Format(Enum::"LT SameApp Enum C"::Extra));
        Observer.Observe('D Draft (base, caption, no unit)', Format(Enum::"LT SameApp Enum D"::Draft));
        Observer.Observe('D Extra (extension, EnumExtension unit)', Format(Enum::"LT SameApp Enum D"::Extra));
        Observer.Observe('D ExtPlain (extension, no unit)', Format(Enum::"LT SameApp Enum D"::ExtPlain));
        GlobalLanguage(Saved);
    end;

    local procedure EvalA(var Observer: Codeunit "Probe Observer"; Input: Text)
    var
        Value: Enum "LT SameApp Enum A";
        Ok: Boolean;
    begin
        Value := Enum::"LT SameApp Enum A"::Plain;
        Ok := Evaluate(Value, Input);
        Observer.Observe('A Evaluate ' + Input, Format(Ok) + ' ' + Format(Value.AsInteger()));
    end;

    local procedure EvalB(var Observer: Codeunit "Probe Observer"; Input: Text)
    var
        Value: Enum "LT SameApp Enum B";
        Ok: Boolean;
    begin
        Value := Enum::"LT SameApp Enum B"::Ready;
        Ok := Evaluate(Value, Input);
        Observer.Observe('B Evaluate ' + Input, Format(Ok) + ' ' + Format(Value.AsInteger()));
    end;

    local procedure EvalC(var Observer: Codeunit "Probe Observer"; Input: Text)
    var
        Value: Enum "LT SameApp Enum C";
        Ok: Boolean;
    begin
        Value := Enum::"LT SameApp Enum C"::Ready;
        Ok := Evaluate(Value, Input);
        Observer.Observe('C Evaluate ' + Input, Format(Ok) + ' ' + Format(Value.AsInteger()));
    end;

    local procedure EvalD(var Observer: Codeunit "Probe Observer"; Input: Text)
    var
        Value: Enum "LT SameApp Enum D";
        Ok: Boolean;
    begin
        Value := Enum::"LT SameApp Enum D"::Ready;
        Ok := Evaluate(Value, Input);
        Observer.Observe('D Evaluate ' + Input, Format(Ok) + ' ' + Format(Value.AsInteger()));
    end;

    local procedure EvaluateA(var Observer: Codeunit "Probe Observer"; Language: Integer)
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(Language);
        EvalA(Observer, 'Concept NL');
        EvalA(Observer, 'Draft EN');
        EvalA(Observer, 'Extra ExtNL');
        EvalA(Observer, 'Extra EN');
        EvalA(Observer, 'Extra');
        EvalA(Observer, 'Merged EnumNL');
        EvalA(Observer, 'Merged EN');
        EvalA(Observer, 'Merged');
        EvalA(Observer, 'Both ExtNL');
        EvalA(Observer, 'Both EnumNL');
        EvalA(Observer, 'Both EN');
        EvalA(Observer, 'ExtPlain EN');
        EvalA(Observer, '10');
        GlobalLanguage(Saved);
    end;

    local procedure EvaluateBCD(var Observer: Codeunit "Probe Observer"; Language: Integer)
    var
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(Language);
        EvalB(Observer, 'Draft');
        EvalB(Observer, 'Extra ExtNL');
        EvalB(Observer, 'Extra EN');
        EvalB(Observer, 'Extra');
        EvalC(Observer, 'Merged EnumNL');
        EvalC(Observer, 'Merged EN');
        EvalC(Observer, 'Extra ExtNL');
        EvalC(Observer, 'Extra EN');
        EvalD(Observer, 'Draft EN');
        EvalD(Observer, 'Extra ExtNL');
        EvalD(Observer, 'Extra EN');
        EvalD(Observer, 'Extra');
        GlobalLanguage(Saved);
    end;

    [Test]
    procedure FormatA_Dutch()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormatA(Observer, 1043);
        Observer.Expect('A Draft (base, Enum unit)', 'Concept NL');
        Observer.Expect('A Ready (base, Enum unit)', 'Gereed NL');
        Observer.Expect('A Plain (base, no unit)', 'Plain EN');
        Observer.Expect('A Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('A Merged (extension, Enum unit)', 'Merged EnumNL');
        Observer.Expect('A ExtPlain (extension, no unit)', 'ExtPlain EN');
        Observer.Expect('A Both (extension, both units)', 'Both EnumNL');
        Observer.Verify();
    end;

    [Test]
    procedure FormatA_Belgian()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormatA(Observer, 2067);
        Observer.Expect('A Draft (base, Enum unit)', 'Concept NL');
        Observer.Expect('A Ready (base, Enum unit)', 'Gereed NL');
        Observer.Expect('A Plain (base, no unit)', 'Plain EN');
        Observer.Expect('A Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('A Merged (extension, Enum unit)', 'Merged EnumNL');
        Observer.Expect('A ExtPlain (extension, no unit)', 'ExtPlain EN');
        Observer.Expect('A Both (extension, both units)', 'Both EnumNL');
        Observer.Verify();
    end;

    [Test]
    procedure FormatA_English()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormatA(Observer, 1033);
        Observer.Expect('A Draft (base, Enum unit)', 'Draft EN');
        Observer.Expect('A Ready (base, Enum unit)', 'Ready EN');
        Observer.Expect('A Plain (base, no unit)', 'Plain EN');
        Observer.Expect('A Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('A Merged (extension, Enum unit)', 'Merged EN');
        Observer.Expect('A ExtPlain (extension, no unit)', 'ExtPlain EN');
        Observer.Expect('A Both (extension, both units)', 'Both EN');
        Observer.Verify();
    end;

    [Test]
    procedure FormatBCD_Dutch()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormatBCD(Observer, 1043);
        Observer.Expect('B Draft (base, no caption)', 'Draft');
        Observer.Expect('B Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('B ExtPlain (extension, no unit)', 'ExtPlain EN');
        Observer.Expect('C Draft (base, no caption)', 'Draft');
        Observer.Expect('C Merged (extension, Enum unit)', 'Merged EnumNL');
        Observer.Expect('C Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('D Draft (base, caption, no unit)', 'Draft EN');
        Observer.Expect('D Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('D ExtPlain (extension, no unit)', 'ExtPlain EN');
        Observer.Verify();
    end;

    [Test]
    procedure FormatBCD_Belgian()
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormatBCD(Observer, 2067);
        Observer.Expect('B Draft (base, no caption)', 'Draft');
        Observer.Expect('B Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('B ExtPlain (extension, no unit)', 'ExtPlain EN');
        Observer.Expect('C Draft (base, no caption)', 'Draft');
        Observer.Expect('C Merged (extension, Enum unit)', 'Merged EnumNL');
        Observer.Expect('C Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('D Draft (base, caption, no unit)', 'Draft EN');
        Observer.Expect('D Extra (extension, EnumExtension unit)', 'Extra EN');
        Observer.Expect('D ExtPlain (extension, no unit)', 'ExtPlain EN');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateA_Dutch()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvaluateA(Observer, 1043);
        Observer.Expect('A Evaluate Concept NL', 'Ja 0');
        Observer.Expect('A Evaluate Draft EN', 'Nee 2');
        Observer.Expect('A Evaluate Extra ExtNL', 'Nee 2');
        Observer.Expect('A Evaluate Extra EN', 'Ja 10');
        Observer.Expect('A Evaluate Extra', 'Ja 10');
        Observer.Expect('A Evaluate Merged EnumNL', 'Ja 11');
        Observer.Expect('A Evaluate Merged EN', 'Nee 2');
        Observer.Expect('A Evaluate Merged', 'Ja 11');
        Observer.Expect('A Evaluate Both ExtNL', 'Nee 2');
        Observer.Expect('A Evaluate Both EnumNL', 'Ja 13');
        Observer.Expect('A Evaluate Both EN', 'Nee 2');
        Observer.Expect('A Evaluate ExtPlain EN', 'Ja 12');
        Observer.Expect('A Evaluate 10', 'Ja 10');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateA_Belgian()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvaluateA(Observer, 2067);
        Observer.Expect('A Evaluate Concept NL', 'Ja 0');
        Observer.Expect('A Evaluate Draft EN', 'Nee 2');
        Observer.Expect('A Evaluate Extra ExtNL', 'Nee 2');
        Observer.Expect('A Evaluate Extra EN', 'Ja 10');
        Observer.Expect('A Evaluate Extra', 'Ja 10');
        Observer.Expect('A Evaluate Merged EnumNL', 'Ja 11');
        Observer.Expect('A Evaluate Merged EN', 'Nee 2');
        Observer.Expect('A Evaluate Merged', 'Ja 11');
        Observer.Expect('A Evaluate Both ExtNL', 'Nee 2');
        Observer.Expect('A Evaluate Both EnumNL', 'Ja 13');
        Observer.Expect('A Evaluate Both EN', 'Nee 2');
        Observer.Expect('A Evaluate ExtPlain EN', 'Ja 12');
        Observer.Expect('A Evaluate 10', 'Ja 10');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateA_English()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvaluateA(Observer, 1033);
        Observer.Expect('A Evaluate Concept NL', 'No 2');
        Observer.Expect('A Evaluate Draft EN', 'Yes 0');
        Observer.Expect('A Evaluate Extra ExtNL', 'No 2');
        Observer.Expect('A Evaluate Extra EN', 'Yes 10');
        Observer.Expect('A Evaluate Extra', 'Yes 10');
        Observer.Expect('A Evaluate Merged EnumNL', 'No 2');
        Observer.Expect('A Evaluate Merged EN', 'Yes 11');
        Observer.Expect('A Evaluate Merged', 'Yes 11');
        Observer.Expect('A Evaluate Both ExtNL', 'No 2');
        Observer.Expect('A Evaluate Both EnumNL', 'No 2');
        Observer.Expect('A Evaluate Both EN', 'Yes 13');
        Observer.Expect('A Evaluate ExtPlain EN', 'Yes 12');
        Observer.Expect('A Evaluate 10', 'Yes 10');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateBCD_Dutch()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvaluateBCD(Observer, 1043);
        Observer.Expect('B Evaluate Draft', 'Ja 0');
        Observer.Expect('B Evaluate Extra ExtNL', 'Nee 1');
        Observer.Expect('B Evaluate Extra EN', 'Ja 10');
        Observer.Expect('B Evaluate Extra', 'Ja 10');
        Observer.Expect('C Evaluate Merged EnumNL', 'Ja 10');
        Observer.Expect('C Evaluate Merged EN', 'Nee 1');
        Observer.Expect('C Evaluate Extra ExtNL', 'Nee 1');
        Observer.Expect('C Evaluate Extra EN', 'Ja 11');
        Observer.Expect('D Evaluate Draft EN', 'Ja 0');
        Observer.Expect('D Evaluate Extra ExtNL', 'Nee 1');
        Observer.Expect('D Evaluate Extra EN', 'Ja 10');
        Observer.Expect('D Evaluate Extra', 'Ja 10');
        Observer.Verify();
    end;

    [Test]
    procedure EvaluateBCD_Belgian()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EvaluateBCD(Observer, 2067);
        Observer.Expect('B Evaluate Draft', 'Ja 0');
        Observer.Expect('B Evaluate Extra ExtNL', 'Nee 1');
        Observer.Expect('B Evaluate Extra EN', 'Ja 10');
        Observer.Expect('B Evaluate Extra', 'Ja 10');
        Observer.Expect('C Evaluate Merged EnumNL', 'Ja 10');
        Observer.Expect('C Evaluate Merged EN', 'Nee 1');
        Observer.Expect('C Evaluate Extra ExtNL', 'Nee 1');
        Observer.Expect('C Evaluate Extra EN', 'Ja 11');
        Observer.Expect('D Evaluate Draft EN', 'Ja 0');
        Observer.Expect('D Evaluate Extra ExtNL', 'Nee 1');
        Observer.Expect('D Evaluate Extra EN', 'Ja 10');
        Observer.Expect('D Evaluate Extra', 'Ja 10');
        Observer.Verify();
    end;
}
