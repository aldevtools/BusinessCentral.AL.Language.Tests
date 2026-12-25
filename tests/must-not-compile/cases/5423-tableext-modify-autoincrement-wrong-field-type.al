// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'SqlTimestamp' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0844 | The property 'AutoIncrement' can only be used if the field's type is one of these values: 'BigInteger,Boolean,Date,Decimal,Duration,Integer,Time,DateTime'.
// @expect AL0843 | The property 'SqlTimestamp' can only be used if the field's type is 'BigInteger'.
// @expect AL0844 | The property 'AutoIncrement' can only be used if the field's type is one of these values: 'BigInteger,Boolean,Date,Decimal,Duration,Integer,Time,DateTime'.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sqltimestamp-property
// AutoIncrement and SqlTimestamp in a modify of a field whose type does not take the property (al-runner issue 11264): AL0246 as in 5421,
// and AL0844 or AL0843 for the type. On an added field the AL0404 stands alone (5414).
table 58398 "MNC TXT Base"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Text[10]) { }
        field(3; B; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58398 "MNC TXT Ext" extends "MNC TXT Base"
{
    fields
    {
        modify(A) { AutoIncrement = true; }
        modify(B) { SqlTimestamp = true; }
        modify(SystemId) { AutoIncrement = true; }
    }
}
