// @expect AL0133 | Argument 1: cannot convert from 'array[3] of SecretText' to 'var array[] of Joker'
// Clear on an array of SecretText (al-runner 10653): the array converts to no array parameter of Clear. (CopyArray on two arrays of SecretText compiles.)
codeunit 50000 "MNC Array Of SecretText"
{
    local procedure UseSecrets()
    var
        S: array[3] of SecretText;
    begin
        Clear(S);
    end;
}
