// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own codeunits 76526 and 76527; the app's Translations/AL Language Coverage Tests.nl-NL.xlf
//   (units "Codeunit XUS Labels - NamedType ...").
// Probe: al-runner issue 9625 (assumption xliff-unit-state), readings first taken by SShadowS on BC 28.4. Each label has an nl-NL
//   unit whose <target> carries one XLIFF 1.2 `state` value (translated, needs-translation, needs-review-translation, final,
//   signed-off, new, needs-adaptation, needs-l10n, needs-review-adaptation, needs-review-l10n) or none; two more units have an empty
//   <target/> (state needs-translation and translated). The test reads every label under GlobalLanguage 1043.
// Facts: see the Expect lines; written against BC 27.5, 28.5 and 29.0 as a standalone app first, then this case.
// BC versions: 27 - 29

codeunit 76526 "XUS Labels"
{
    var
        StTranslatedLbl: Label 'Xus translated';
        StNeedsTranslationLbl: Label 'Xus needs-translation';
        StNeedsReviewTranslationLbl: Label 'Xus needs-review-translation';
        StFinalLbl: Label 'Xus final';
        StSignedOffLbl: Label 'Xus signed-off';
        StNewLbl: Label 'Xus new';
        StNeedsAdaptationLbl: Label 'Xus needs-adaptation';
        StNeedsL10nLbl: Label 'Xus needs-l10n';
        StNeedsReviewAdaptationLbl: Label 'Xus needs-review-adaptation';
        StNeedsReviewL10nLbl: Label 'Xus needs-review-l10n';
        StNoStateLbl: Label 'Xus no state';
        EmptyNeedsTranslationLbl: Label 'Xus empty needs-translation';
        EmptyTranslatedLbl: Label 'Xus empty translated';

    procedure Get(Name: Text): Text
    begin
        case Name of
            'translated':
                exit(StTranslatedLbl);
            'needs-translation':
                exit(StNeedsTranslationLbl);
            'needs-review-translation':
                exit(StNeedsReviewTranslationLbl);
            'final':
                exit(StFinalLbl);
            'signed-off':
                exit(StSignedOffLbl);
            'new':
                exit(StNewLbl);
            'needs-adaptation':
                exit(StNeedsAdaptationLbl);
            'needs-l10n':
                exit(StNeedsL10nLbl);
            'needs-review-adaptation':
                exit(StNeedsReviewAdaptationLbl);
            'needs-review-l10n':
                exit(StNeedsReviewL10nLbl);
            'no state':
                exit(StNoStateLbl);
            'empty needs-translation':
                exit(EmptyNeedsTranslationLbl);
            'empty translated':
                exit(EmptyTranslatedLbl);
        end;
    end;
}

codeunit 76527 "XUS Unit State Tests"
{
    Subtype = Test;

    [Test]
    procedure Xliff_TargetState_EveryValue_Nl()
    var
        Observer: Codeunit "Probe Observer";
        Labels: Codeunit "XUS Labels";
        Names: List of [Text];
        Name: Text;
        Values: List of [Text];
        I: Integer;
    begin
        Names.AddRange('translated', 'needs-translation', 'needs-review-translation', 'final', 'signed-off', 'new', 'needs-adaptation');
        Names.AddRange('needs-l10n', 'needs-review-adaptation', 'needs-review-l10n', 'no state', 'empty needs-translation', 'empty translated');
        GlobalLanguage(1043);
        foreach Name in Names do
            Values.Add(Labels.Get(Name));
        GlobalLanguage(1033);
        for I := 1 to Names.Count() do
            Observer.Observe('nl_' + Names.Get(I), Values.Get(I));
        Observer.Observe('en_translated', Labels.Get('translated'));
        Observer.Expect('nl_translated', 'Doel translated');
        Observer.Expect('nl_needs-translation', 'Doel needs-translation');
        Observer.Expect('nl_needs-review-translation', 'Doel needs-review-translation');
        Observer.Expect('nl_final', 'Doel final');
        Observer.Expect('nl_signed-off', 'Doel signed-off');
        Observer.Expect('nl_new', 'Doel new');
        Observer.Expect('nl_needs-adaptation', 'Doel needs-adaptation');
        Observer.Expect('nl_needs-l10n', 'Doel needs-l10n');
        Observer.Expect('nl_needs-review-adaptation', 'Doel needs-review-adaptation');
        Observer.Expect('nl_needs-review-l10n', 'Doel needs-review-l10n');
        Observer.Expect('nl_no state', 'Doel no state');
        Observer.Expect('nl_empty needs-translation', 'Xus empty needs-translation');
        Observer.Expect('nl_empty translated', 'Xus empty translated');
        Observer.Expect('en_translated', 'Xus translated');
        Observer.Verify();
    end;
}
