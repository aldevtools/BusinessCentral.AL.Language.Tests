// @expect AL0124 | The property '"Unique"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A name in quotes in one table extension, between others whose plain names are AL0246 (5421) and AL0404 (1491) on their own: only the
// AL0124, for the extensions before it and after it (al-runner issue 11264).
table 55054 "MNC TXE Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55054 "MNC TXE Ext 1" extends "MNC TXE Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 55055 "MNC TXE Ext 2" extends "MNC TXE Base"
{
    keys { key(K55055; A) { Unique = true; } }
}

tableextension 55056 "MNC TXE Ext 3" extends "MNC TXE Base"
{
    keys { key(K55056; A) { "Unique" = true; } }
}

tableextension 55057 "MNC TXE Ext 4" extends "MNC TXE Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 55058 "MNC TXE Ext 5" extends "MNC TXE Base"
{
    keys { key(K55058; A) { Unique = true; } }
}
