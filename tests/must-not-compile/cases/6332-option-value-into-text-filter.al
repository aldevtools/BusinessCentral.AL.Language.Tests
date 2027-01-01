// An Option field, variable or member cannot be passed to SetRange or SetFilter of a Text field (al-runner PR 12801).
// @expect AL0193 | Argument 2: cannot convert from 'Option' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 3: cannot convert from 'Option' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 2: cannot convert from 'Option' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 2: cannot convert from 'Integer' to the type of Argument 1 'Text[100]'

table 50000 "MNC Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Txt; Text[100]) { }
        field(3; Opt; Option) { OptionMembers = Alpha,Beta; }
    }
}

codeunit 50001 "MNC Forms"
{
    procedure Forms()
    var
        R: Record "MNC Row";
        OV: Option Alpha,Beta;
    begin
        R.SetRange(Txt, R.Opt);
        R.SetFilter(Txt, '%1', R.Opt);
        R.SetRange(Txt, OV);
        R.SetRange(Txt, R.Opt::Beta);
    end;
}
