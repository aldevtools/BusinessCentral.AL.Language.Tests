// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// A table with properties and no sections: the three AL0104 of a missing fields section.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56494 "MNC SO4246 T"
{
    DataClassification = CustomerContent;
}
