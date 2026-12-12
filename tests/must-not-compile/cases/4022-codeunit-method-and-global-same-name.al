// @expect AL0155 | A member of type Method with name 'X' is already defined in Codeunit 'MNC C4022' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0155 | A member of type GlobalVariable with name 'X' is already defined in Codeunit 'MNC C4022' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// A codeunit declares a procedure and a global variable of the same name; the procedure and the global are all the case needs.
// Found by the corpus CI of PR 2168 (BC 27.5, 28.5 and 29.0: AL0155 for the method, then for the global variable); al-runner
// compiled that file.
codeunit 54022 "MNC C4022"
{
    procedure X(): Boolean
    begin
        exit(Y);
    end;

    var
        X: Boolean;
        Y: Boolean;
}
