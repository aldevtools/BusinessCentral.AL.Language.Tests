// Evaluate gives an Action these values, AL has no name for them (al-language "DTY Action Values Tests").
// @expect AL0132 | 'Action' does not contain a definition for 'CloseOK'
// @expect AL0132 | 'Action' does not contain a definition for 'FormHelp'
// @expect AL0132 | 'Action' does not contain a definition for 'Print'
// @expect AL0132 | 'Action' does not contain a definition for 'Preview'
// @expect AL0132 | 'Action' does not contain a definition for 'ExcelDataset'
codeunit 50000 "MNC Action Hidden Members"
{
    procedure Members()
    var
        A: Action;
    begin
        A := Action::CloseOK;
        A := Action::FormHelp;
        A := Action::Print;
        A := Action::Preview;
        A := Action::ExcelDataset;
    end;
}
