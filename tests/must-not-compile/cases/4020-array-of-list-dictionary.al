// @expect AL0408 | The type 'Dictionary' cannot be used as a type argument in this context.
// @expect AL0408 | The type 'Dictionary' cannot be used as a type argument in this context.
// @expect AL0408 | The type 'Dictionary' cannot be used as a type argument in this context.
// @expect AL0408 | The type 'List' cannot be used as a type argument in this context.
// @expect AL0408 | The type 'List' cannot be used as a type argument in this context.
// @expect AL0408 | The type 'List' cannot be used as a type argument in this context.
// Arrays of List and Dictionary (al-runner 10653): a List or Dictionary cannot be an array element type, as a global, a local and a parameter.
codeunit 50000 "MNC Array Of List"
{
    var
        GlobalLists: array[3] of List of [Text];
        GlobalDicts: array[3] of Dictionary of [Text, Integer];

    local procedure Take(var ParamLists: array[3] of List of [Integer]; var ParamDicts: array[3] of Dictionary of [Integer, Text])
    var
        LocalLists: array[3] of List of [Text];
        LocalDicts: array[3] of Dictionary of [Text, Text];
    begin
    end;
}
