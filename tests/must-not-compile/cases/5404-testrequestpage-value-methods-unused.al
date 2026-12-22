// @expect AL0192 | The return value must be used for the method 'Cancel'
// @expect AL0192 | The return value must be used for the method 'Caption'
// @expect AL0192 | The return value must be used for the method 'Editable'
// @expect AL0192 | The return value must be used for the method 'GetValidationError'
// @expect AL0192 | The return value must be used for the method 'IsExpanded'
// @expect AL0192 | The return value must be used for the method 'OK'
// @expect AL0192 | The return value must be used for the method 'Preview'
// @expect AL0192 | The return value must be used for the method 'Print'
// @expect AL0192 | The return value must be used for the method 'Schedule'
// @expect AL0192 | The return value must be used for the method 'ValidationErrorCount'
// A TestRequestPage method that returns a value, called as a plain statement in a RequestPageHandler, does not compile.
// Expand, FindFirstField, FindNextField, FindPreviousField, First, GoToKey, GoToRecord, Last, New, Next, Previous, SaveAsExcel,
// SaveAsPdf, SaveAsWord and SaveAsXml as statements compile.
// CI does not compile must-not-compile cases: the @expect lines come from a local compile with the AL compiler 30.0.43
// (the build the corpus CI installs), which gives these diagnostics and no other on the System symbols of BC 27.5, 28.5
// and 29.0; check-must-not-compile.py passes on the BC 29 symbols.
table 58300 "MNC 5404 Row"
{
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { } }
}
report 58301 "MNC 5404 Report"
{
    ProcessingOnly = true;
    dataset { dataitem(D; "MNC 5404 Row") { } }
    requestpage { layout { area(Content) { field(Opt; OptV) { } } } }
    var
        OptV: Integer;
}
codeunit 58302 "MNC 5404 TestRequestPage"
{
    Subtype = Test;

    [RequestPageHandler]
    procedure Handler(var RP: TestRequestPage "MNC 5404 Report")
    var
        R: Record "MNC 5404 Row";
    begin
        RP.Cancel();
        RP.Caption();
        RP.Editable();
        RP.Expand(true);
        RP.FindFirstField(RP.Opt, '');
        RP.FindNextField(RP.Opt, '');
        RP.FindPreviousField(RP.Opt, '');
        RP.First();
        RP.GetValidationError(1);
        RP.GoToKey('');
        RP.GoToRecord(R);
        RP.IsExpanded();
        RP.Last();
        RP.New();
        RP.Next();
        RP.OK();
        RP.Preview();
        RP.Previous();
        RP.Print();
        RP.SaveAsExcel('x');
        RP.SaveAsPdf('x');
        RP.SaveAsWord('x');
        RP.SaveAsXml('x', 'y');
        RP.Schedule();
        RP.ValidationErrorCount();
    end;
}
