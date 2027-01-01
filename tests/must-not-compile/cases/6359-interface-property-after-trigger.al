// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// A property of an interface after a trigger. The trigger gives no AL0612 next to the syntax error.
interface "MNC TN Interface 6359"
{
    trigger OnFoo()
    begin
    end;

    Access = Public;
}
