// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected.
// @expect AL0104 | Syntax error, ';' expected
// Class found by the corpus CI of PR 2186 (BC 27.5 and 29.0: AL0104 at the period of a field named No.); The same class: al-runner already refuses this position.
// A name that is not letters, digits and underscores must be in double quotes: a procedure parameter named No. (a period), unquoted. One object, one fault.
codeunit 55452 "MNC C5452"
{
    procedure P(No.: Integer)
    begin
    end;
}
