// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// Class found by the corpus CI of PR 2186 (BC 27.5 and 29.0: AL0104 at the period of a field named No.); al-runner compiled that file.
// A name that is not letters, digits and underscores must be in double quotes: an enum value named No. (a period), unquoted. One object, one fault.
enum 55455 "MNC E5455"
{
    value(0; No.) { }
}
