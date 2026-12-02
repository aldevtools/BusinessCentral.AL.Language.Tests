// Probe: Evaluate/Format of enums and DateFormula, InitValue of a DateFormula, Clear, CopyFilter, TableFilter,
// Format(Record) with FlowFilter / unloaded Blob, arrays of Option, ClientType and ExecutionMode members.
codeunit 56988 "Probe Type Forms Evaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Enum_Evaluate_Forms()
    var
        K: Enum "Probe Ty Kind";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('exactName_result', Format(Evaluate(K, 'Beta Gamma')));
        Observer.Observe('exactName_value', Format(K, 0, 2));
        K := K::None;
        Observer.Observe('lowerName_result', Format(Evaluate(K, 'beta gamma')));
        Observer.Observe('lowerName_value', Format(K, 0, 2));
        K := K::None;
        Observer.Observe('caption_result', Format(Evaluate(K, 'No Kind')));
        K := K::None;
        Observer.Observe('ordinalText_result', Format(Evaluate(K, '5')));
        Observer.Observe('ordinalText_value', Format(K, 0, 2));
        K := K::None;
        Observer.Observe('format9ordinal_result', Format(Evaluate(K, '5', 9)));
        Observer.Observe('format9name_result', Format(Evaluate(K, 'Alpha', 9)));
        Observer.Observe('unknown_result', Format(Evaluate(K, 'Nope')));
        Observer.Observe('unknownOrdinal_result', Format(Evaluate(K, '7')));
        Observer.Expect('exactName_result', 'Yes');
        Observer.Expect('exactName_value', '5');
        Observer.Expect('lowerName_result', 'Yes');
        Observer.Expect('lowerName_value', '5');
        Observer.Expect('caption_result', 'Yes');
        Observer.Expect('ordinalText_result', 'Yes');
        Observer.Expect('ordinalText_value', '5');
        Observer.Expect('format9ordinal_result', 'Yes');
        Observer.Expect('format9name_result', 'Yes');
        Observer.Expect('unknown_result', 'No');
        Observer.Expect('unknownOrdinal_result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure DateFormula_Evaluate_FormatNumberTwo_NonEnglish()
    var
        DF: DateFormula;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('german1T_result', Format(Evaluate(DF, '1T', 2)));
        Observer.Observe('german1T_value', Format(DF));
        Clear(DF);
        Observer.Observe('german1M_format2', Format(Evaluate(DF, '1M', 2)));
        Clear(DF);
        Observer.Observe('english1D_format2', Format(Evaluate(DF, '1D', 2)));
        Observer.Observe('english1D_value', Format(DF));
        Clear(DF);
        Observer.Observe('english1D_format0', Format(Evaluate(DF, '1D', 0)));
        Observer.Observe('english1D_format0_value', Format(DF));
        Clear(DF);
        Observer.Observe('lowerWithBrackets', Format(Evaluate(DF, '<1m + cm>')));
        Observer.Observe('lowerWithBrackets_value', Format(DF));
        Observer.Expect('german1T_result', 'No');
        Observer.Expect('german1T_value', '');
        Observer.Expect('german1M_format2', 'Yes');
        Observer.Expect('english1D_format2', 'Yes');
        Observer.Expect('english1D_value', '1D');
        Observer.Expect('english1D_format0', 'Yes');
        Observer.Expect('english1D_format0_value', '1D');
        Observer.Expect('lowerWithBrackets', 'Yes');
        Observer.Expect('lowerWithBrackets_value', '1M+CM');
        Observer.Verify();
    end;
}
