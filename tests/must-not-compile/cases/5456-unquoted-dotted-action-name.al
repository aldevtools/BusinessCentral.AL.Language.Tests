// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// Found through corpus PR 2186, whose CI reported AL0104 at a table field named No.; al-runner compiles this case.
// A name that is not letters, digits and underscores must be in double quotes: a page action named Do.It (a period), unquoted. One object, one fault.
page 55456 "MNC P5456"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            action(Do.It) { }
        }
    }
}
