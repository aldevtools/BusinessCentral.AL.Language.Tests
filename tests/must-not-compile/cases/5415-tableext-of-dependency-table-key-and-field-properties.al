// @expect AL0404 | Property 'AutoIncrement' is not allowed on a table extension.
// @expect AL0404 | Property 'SqlTimestamp' is not allowed on a table extension.
// @expect AL0404 | Property 'Clustered' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @depends AL Language XApp A
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sqltimestamp-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// The four properties on a field and a key that a table extension adds to a table of another app (al-runner issue 11264); 1491 and 1498
// extend a table of the same app.
tableextension 58386 "MNC TXA Ext" extends "XA XRE Base Line"
{
    fields
    {
        field(55413; "MNC TXA E1"; Integer) { AutoIncrement = true; }
        field(55414; "MNC TXA E2"; BigInteger) { SqlTimestamp = true; }
    }
    keys
    {
        key(MncTxaK1; "MNC TXA E1") { Clustered = true; }
        key(MncTxaK2; "MNC TXA E1", "Entry No.") { Unique = true; }
    }
}
