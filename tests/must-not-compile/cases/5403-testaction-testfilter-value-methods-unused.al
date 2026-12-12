// @expect AL0192 | The return value must be used for the method 'Enabled'
// @expect AL0192 | The return value must be used for the method 'Visible'
// @expect AL0192 | The return value must be used for the method 'CurrentKey'
// @expect AL0192 | The return value must be used for the method 'GetFilter'
// A TestAction or TestFilter method that returns a value, called as a plain statement on a local TestPage, does not compile.
// TestAction.Invoke, TestFilter.Ascending, SetCurrentKey and SetFilter as statements compile.
// CI does not compile must-not-compile cases: the @expect lines come from a local compile with the AL compiler 30.0.43
// (the build the corpus CI installs), which gives these diagnostics and no other on the System symbols of BC 27.5, 28.5
// and 29.0; check-must-not-compile.py passes on the BC 29 symbols.
table 58290 "MNC 5403 Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
    }
    keys { key(PK; "No.") { } }
}
page 58291 "MNC 5403 Lines"
{
    PageType = ListPart;
    SourceTable = "MNC 5403 Row";
    layout { area(Content) { repeater(R) { field(KindCtl; Rec.Kind) { } } } }
}
page 58292 "MNC 5403 Card"
{
    PageType = Card;
    SourceTable = "MNC 5403 Row";
    layout
    {
        area(Content)
        {
            field(KindCtl; Rec.Kind) { }
            part(Lines; "MNC 5403 Lines") { }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin end; } } }
}
codeunit 58293 "MNC 5403 TestAction"
{
    procedure Probe()
    var
        P: TestPage "MNC 5403 Card";
    begin
        P.Act.Enabled();
        P.Act.Invoke();
        P.Act.Visible();
        P.Filter.Ascending();
        P.Filter.CurrentKey();
        P.Filter.GetFilter(Kind);
        P.Filter.SetCurrentKey(Kind);
        P.Filter.SetFilter(Kind, '');
    end;
}
