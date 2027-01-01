// A typed enum value cannot be passed to SetRange or SetFilter of a Text or Code field: only a Variant or FieldRef.Value() can
// carry it there (al-runner PR 12801).
// @expect AL0193 | Argument 2: cannot convert from 'Enum "MNC Kind"' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 3: cannot convert from 'Enum "MNC Kind"' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 2: cannot convert from 'Enum "MNC Kind"' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 2: cannot convert from 'Enum "MNC Kind"' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 2: cannot convert from 'Enum "MNC Kind"' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 2: cannot convert from 'Enum "MNC Kind"' to the type of Argument 1 'Text[100]'
// @expect AL0193 | Argument 2: cannot convert from 'Enum "MNC Kind"' to the type of Argument 1 'Code[20]'

enum 50000 "MNC Kind"
{
    value(0; Alpha) { }
    value(1; Beta) { }
}

table 50000 "MNC Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Txt; Text[100]) { }
        field(3; Cd; Code[20]) { }
        field(4; Kind; Enum "MNC Kind") { }
    }
}

codeunit 50001 "MNC Forms"
{
    procedure Ret(): Enum "MNC Kind"
    begin
    end;

    procedure Forms()
    var
        R: Record "MNC Row";
        E: Enum "MNC Kind";
    begin
        R.SetRange(Txt, Enum::"MNC Kind"::Beta);
        R.SetFilter(Txt, '%1', Enum::"MNC Kind"::Beta);
        R.SetRange(Txt, R.Kind);
        R.SetRange(Txt, E);
        R.SetRange(Txt, Ret());
        R.SetRange(Txt, Enum::"MNC Kind".FromInteger(1));
        R.SetRange(Cd, Enum::"MNC Kind"::Beta);
    end;
}
