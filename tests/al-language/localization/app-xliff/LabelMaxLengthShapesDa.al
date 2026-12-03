// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maxlength-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own objects 75830-75833 (LOC LabelMax ...), Translations/AL Language Coverage
//   Tests.da-DK.xlf (its units for this file's labels).
// Probe (al-runner issue 10099): a translated Label with MaxLength in shapes TranslatedCaptionsDa.al does not measure. That file
//   measures a global Label of a codeunit whose unit has maxwidth equal to MaxLength and an ASCII target (LabelsWithMaxLength):
//   BC returns the first MaxLength characters. This file reads each shape under GlobalLanguage 1030 (Danish, translated) and 1033
//   (English, source text), as '<value>|<StrLen>'; the language is restored at the end of each test:
//   1. a unit without maxwidth (MaxLength 6, target 'Abcdefgh');
//   2. a unit with maxwidth smaller than MaxLength (maxwidth 3, MaxLength 6, target 'Abcdefgh');
//   3. a unit with maxwidth larger than MaxLength (maxwidth 10, MaxLength 6, target 'Abcdefgh');
//   4. a local Label of a codeunit procedure (MaxLength 3, maxwidth 3, target 'Abcdef');
//   5. a global Label of a table (MaxLength 3, maxwidth 3, target 'Abcdef');
//   6. a global Label of a page (MaxLength 3, maxwidth 3, target 'Abcdef');
//   7. a target with a character outside the BMP (MaxLength 3, maxwidth 3, target 'Ab' + U+1F600 + 'cd'): the value, StrLen and
//      the UTF-16 code units, which tell a cut at 3 UTF-16 units from a cut at 3 characters.
//   An observe round: each test fails on purpose with its readings; the corpus CI's first run measures them on 27.5, 28.5 and 29.0.
// BC versions: 27, 28, 29 by CI

// local object: a table with a global Label (shape 5).
table 75830 "LOC LabelMax Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        TableCutLbl: Label 'Tc', MaxLength = 3;

    procedure TableCut(): Text
    begin
        exit(TableCutLbl);
    end;
}

// local object: a page with a global Label (shape 6); the test only calls its procedure, the page is never run.
page 75831 "LOC LabelMax Page"
{
    PageType = Card;
    UsageCategory = None;

    var
        PageCutLbl: Label 'Pc', MaxLength = 3;

    procedure PageCut(): Text
    begin
        exit(PageCutLbl);
    end;
}

// local object: the codeunit Labels of shapes 1, 2, 3, 4 and 7.
codeunit 75832 "LOC LabelMax Labels"
{
    var
        NoWidthLbl: Label 'Nw', MaxLength = 6;
        SmallWidthLbl: Label 'Sw', MaxLength = 6;
        LargeWidthLbl: Label 'Lw', MaxLength = 6;
        NonBmpLbl: Label 'Nb', MaxLength = 3;

    procedure NoWidth(): Text
    begin
        exit(NoWidthLbl);
    end;

    procedure SmallWidth(): Text
    begin
        exit(SmallWidthLbl);
    end;

    procedure LargeWidth(): Text
    begin
        exit(LargeWidthLbl);
    end;

    procedure LocalCut(): Text
    var
        LocalCutLbl: Label 'Lc', MaxLength = 3;
    begin
        exit(LocalCutLbl);
    end;

    procedure NonBmp(): Text
    begin
        exit(NonBmpLbl);
    end;
}

codeunit 75833 "LOC LabelMax Tests"
{
    Subtype = Test;

    local procedure Prefix(Language: Integer): Text
    begin
        exit('l' + Format(Language) + '_');
    end;

    local procedure Reading(Value: Text): Text
    begin
        exit(Value + '|' + Format(StrLen(Value)));
    end;

    // The UTF-16 code units of the value, as decimal numbers separated by commas.
    local procedure Units(Value: Text): Text
    var
        I: Integer;
        Code: Integer;
        Result: Text;
    begin
        for I := 1 to StrLen(Value) do begin
            Code := Value[I];
            if I > 1 then
                Result += ',';
            Result += Format(Code);
        end;
        exit(Result);
    end;

    local procedure Languages(var Lang: List of [Integer])
    begin
        Lang.Add(1030);
        Lang.Add(1033);
    end;

    [Test]
    procedure LabelMaxLength_UnitWithoutMaxWidth()
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LOC LabelMax Labels";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
    begin
        Original := GlobalLanguage();
        Languages(Lang);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Observer.Observe(Prefix(Language) + 'no_maxwidth', Reading(Labels.NoWidth()));
        end;
        GlobalLanguage(Original);
        Observer.Finish();
    end;

    [Test]
    procedure LabelMaxLength_MaxWidthSmallerThanMaxLength()
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LOC LabelMax Labels";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
    begin
        Original := GlobalLanguage();
        Languages(Lang);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Observer.Observe(Prefix(Language) + 'maxwidth_smaller', Reading(Labels.SmallWidth()));
        end;
        GlobalLanguage(Original);
        Observer.Finish();
    end;

    [Test]
    procedure LabelMaxLength_MaxWidthLargerThanMaxLength()
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LOC LabelMax Labels";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
    begin
        Original := GlobalLanguage();
        Languages(Lang);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Observer.Observe(Prefix(Language) + 'maxwidth_larger', Reading(Labels.LargeWidth()));
        end;
        GlobalLanguage(Original);
        Observer.Finish();
    end;

    [Test]
    procedure LabelMaxLength_LocalLabel()
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LOC LabelMax Labels";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
    begin
        Original := GlobalLanguage();
        Languages(Lang);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Observer.Observe(Prefix(Language) + 'local', Reading(Labels.LocalCut()));
        end;
        GlobalLanguage(Original);
        Observer.Finish();
    end;

    [Test]
    procedure LabelMaxLength_TableLabel()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LOC LabelMax Row";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
    begin
        Original := GlobalLanguage();
        Languages(Lang);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Observer.Observe(Prefix(Language) + 'table', Reading(Row.TableCut()));
        end;
        GlobalLanguage(Original);
        Observer.Finish();
    end;

    [Test]
    procedure LabelMaxLength_PageLabel()
    var
        Observer: Codeunit "Probe Observer";
        CutPage: Page "LOC LabelMax Page";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
    begin
        Original := GlobalLanguage();
        Languages(Lang);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Observer.Observe(Prefix(Language) + 'page', Reading(CutPage.PageCut()));
        end;
        GlobalLanguage(Original);
        Observer.Finish();
    end;

    [Test]
    procedure LabelMaxLength_NonBmpTarget()
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "LOC LabelMax Labels";
        Original: Integer;
        Language: Integer;
        Lang: List of [Integer];
    begin
        Original := GlobalLanguage();
        Languages(Lang);
        foreach Language in Lang do begin
            GlobalLanguage(Language);
            Observer.Observe(Prefix(Language) + 'non_bmp', Reading(Labels.NonBmp()));
            Observer.Observe(Prefix(Language) + 'non_bmp_units', Units(Labels.NonBmp()));
        end;
        GlobalLanguage(Original);
        Observer.Finish();
    end;
}
