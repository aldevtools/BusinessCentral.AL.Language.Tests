// @expect AL0192 | The return value must be used for the method 'AsBoolean'
// @expect AL0192 | The return value must be used for the method 'AsDate'
// @expect AL0192 | The return value must be used for the method 'AsDateTime'
// @expect AL0192 | The return value must be used for the method 'AsDecimal'
// @expect AL0192 | The return value must be used for the method 'AsInteger'
// @expect AL0192 | The return value must be used for the method 'AsTime'
// @expect AL0192 | The return value must be used for the method 'Caption'
// @expect AL0192 | The return value must be used for the method 'Editable'
// @expect AL0192 | The return value must be used for the method 'Enabled'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetValidationError'
// @expect AL0192 | The return value must be used for the method 'HideValue'
// @expect AL0192 | The return value must be used for the method 'OptionCount'
// @expect AL0192 | The return value must be used for the method 'ShowMandatory'
// @expect AL0192 | The return value must be used for the method 'ValidationErrorCount'
// @expect AL0192 | The return value must be used for the method 'Visible'
// A TestField method that returns a value, called as a plain statement on a field control of a local TestPage, does not compile.
// Activate, AssertEquals, AssistEdit, Drilldown, Invoke, Lookup, SetValue and Value() as statements compile.
// CI does not compile must-not-compile cases: the @expect lines come from a local compile with the AL compiler 30.0.43
// (the build the corpus CI installs), which gives these diagnostics and no other on the System symbols of BC 27.5, 28.5
// and 29.0; check-must-not-compile.py passes on the BC 29 symbols.
table 58260 "MNC 5400 Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
    }
    keys { key(PK; "No.") { } }
}
page 58261 "MNC 5400 Lines"
{
    PageType = ListPart;
    SourceTable = "MNC 5400 Row";
    layout { area(Content) { repeater(R) { field(KindCtl; Rec.Kind) { } } } }
}
page 58262 "MNC 5400 Card"
{
    PageType = Card;
    SourceTable = "MNC 5400 Row";
    layout
    {
        area(Content)
        {
            field(KindCtl; Rec.Kind) { }
            part(Lines; "MNC 5400 Lines") { }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin end; } } }
}
codeunit 58263 "MNC 5400 TestField"
{
    procedure Probe()
    var
        P: TestPage "MNC 5400 Card";
        R: Record "MNC 5400 Row";
    begin
        P.KindCtl.Activate();
        P.KindCtl.AsBoolean();
        P.KindCtl.AsDate();
        P.KindCtl.AsDateTime();
        P.KindCtl.AsDecimal();
        P.KindCtl.AsInteger();
        P.KindCtl.AsTime();
        P.KindCtl.AssertEquals('');
        P.KindCtl.AssistEdit();
        P.KindCtl.Caption();
        P.KindCtl.Drilldown();
        P.KindCtl.Editable();
        P.KindCtl.Enabled();
        P.KindCtl.GetOption(1);
        P.KindCtl.GetValidationError(1);
        P.KindCtl.HideValue();
        P.KindCtl.Invoke();
        P.KindCtl.Lookup();
        P.KindCtl.Lookup(R);
        P.KindCtl.OptionCount();
        P.KindCtl.SetValue('');
        P.KindCtl.ShowMandatory();
        P.KindCtl.ValidationErrorCount();
        P.KindCtl.Value();
        P.KindCtl.Visible();
    end;
}
