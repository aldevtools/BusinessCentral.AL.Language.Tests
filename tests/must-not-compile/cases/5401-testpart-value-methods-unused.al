// @expect AL0192 | The return value must be used for the method 'Caption'
// @expect AL0192 | The return value must be used for the method 'Editable'
// @expect AL0192 | The return value must be used for the method 'Enabled'
// @expect AL0192 | The return value must be used for the method 'GetValidationError'
// @expect AL0192 | The return value must be used for the method 'IsExpanded'
// @expect AL0192 | The return value must be used for the method 'ValidationErrorCount'
// @expect AL0192 | The return value must be used for the method 'Visible'
// A TestPart method that returns a value, called as a plain statement on a part of a local TestPage, does not compile.
// Expand, FindFirstField, FindNextField, FindPreviousField, First, GoToKey, GoToRecord, Last, New, Next and Previous as statements compile.
// CI does not compile must-not-compile cases: the @expect lines come from a local compile with the AL compiler 30.0.43
// (the build the corpus CI installs), which gives these diagnostics and no other on the System symbols of BC 27.5, 28.5
// and 29.0; check-must-not-compile.py passes on the BC 29 symbols.
table 58270 "MNC 5401 Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
    }
    keys { key(PK; "No.") { } }
}
page 58271 "MNC 5401 Lines"
{
    PageType = ListPart;
    SourceTable = "MNC 5401 Row";
    layout { area(Content) { repeater(R) { field(KindCtl; Rec.Kind) { } } } }
}
page 58272 "MNC 5401 Card"
{
    PageType = Card;
    SourceTable = "MNC 5401 Row";
    layout
    {
        area(Content)
        {
            field(KindCtl; Rec.Kind) { }
            part(Lines; "MNC 5401 Lines") { }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin end; } } }
}
codeunit 58273 "MNC 5401 TestPart"
{
    procedure Probe()
    var
        P: TestPage "MNC 5401 Card";
        R: Record "MNC 5401 Row";
    begin
        P.Lines.Caption();
        P.Lines.Editable();
        P.Lines.Enabled();
        P.Lines.Expand(true);
        P.Lines.FindFirstField(P.Lines.KindCtl, '');
        P.Lines.FindNextField(P.Lines.KindCtl, '');
        P.Lines.FindPreviousField(P.Lines.KindCtl, '');
        P.Lines.First();
        P.Lines.GetValidationError(1);
        P.Lines.GoToKey('');
        P.Lines.GoToRecord(R);
        P.Lines.IsExpanded();
        P.Lines.Last();
        P.Lines.New();
        P.Lines.Next();
        P.Lines.Previous();
        P.Lines.ValidationErrorCount();
        P.Lines.Visible();
    end;
}
