// @expect AL0104 | Syntax error, ';' expected
// @expect AL0224 | Expression expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0124 | The property 'Ctl' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0124 | The property 'Rec' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, ';' expected
// Found through corpus PR 2186, whose CI reported AL0104 at a table field named No.; al-runner compiles this case.
// A name that is not letters, digits and underscores must be in double quotes: a page field control named Code.Ctl (a period), unquoted. One fault; the table only supplies the page's source.
table 55454 "MNC T5454"
{
    fields
    {
        field(1; Code; Code[20]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

page 55454 "MNC P5454"
{
    PageType = Card;
    SourceTable = "MNC T5454";

    layout
    {
        area(Content)
        {
            field(Code.Ctl; Rec.Code) { }
        }
    }
}
