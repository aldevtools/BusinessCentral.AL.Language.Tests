// @expect AL0192 | The return value must be used for the method 'Caption'
// @expect AL0192 | The return value must be used for the method 'Edit'
// @expect AL0192 | The return value must be used for the method 'Editable'
// @expect AL0192 | The return value must be used for the method 'GetValidationError'
// @expect AL0192 | The return value must be used for the method 'IsExpanded'
// @expect AL0192 | The return value must be used for the method 'No'
// @expect AL0192 | The return value must be used for the method 'RunPageBackgroundTask'
// @expect AL0192 | The return value must be used for the method 'ValidationErrorCount'
// @expect AL0192 | The return value must be used for the method 'View'
// @expect AL0192 | The return value must be used for the method 'Yes'
// A TestPage method that returns a value, called as a plain statement on a local TestPage, does not compile (OK and Cancel: case 1601).
// Close, Expand, FindFirstField, FindNextField, FindPreviousField, First, GoToKey, GoToRecord, Last, New, Next, OpenEdit, OpenNew,
// OpenView, Previous and Trap as statements compile.
// CI does not compile must-not-compile cases: the @expect lines come from a local compile with the AL compiler 30.0.43
// (the build the corpus CI installs), which gives these diagnostics and no other on the System symbols of BC 27.5, 28.5
// and 29.0; check-must-not-compile.py passes on the BC 29 symbols.
table 58280 "MNC 5402 Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
    }
    keys { key(PK; "No.") { } }
}
page 58281 "MNC 5402 Lines"
{
    PageType = ListPart;
    SourceTable = "MNC 5402 Row";
    layout { area(Content) { repeater(R) { field(KindCtl; Rec.Kind) { } } } }
}
page 58282 "MNC 5402 Card"
{
    PageType = Card;
    SourceTable = "MNC 5402 Row";
    layout
    {
        area(Content)
        {
            field(KindCtl; Rec.Kind) { }
            part(Lines; "MNC 5402 Lines") { }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin end; } } }
}
codeunit 58283 "MNC 5402 TestPage"
{
    procedure Probe()
    var
        P: TestPage "MNC 5402 Card";
        R: Record "MNC 5402 Row";
    begin
        P.Caption();
        P.Close();
        P.Edit();
        P.Editable();
        P.Expand(true);
        P.FindFirstField(P.KindCtl, '');
        P.FindNextField(P.KindCtl, '');
        P.FindPreviousField(P.KindCtl, '');
        P.First();
        P.GetValidationError(1);
        P.GoToKey('');
        P.GoToRecord(R);
        P.IsExpanded();
        P.Last();
        P.New();
        P.Next();
        P.No();
        P.OpenEdit();
        P.OpenNew();
        P.OpenView();
        P.Previous();
        P.RunPageBackgroundTask(1);
        P.Trap();
        P.ValidationErrorCount();
        P.View();
        P.Yes();
    end;
}
