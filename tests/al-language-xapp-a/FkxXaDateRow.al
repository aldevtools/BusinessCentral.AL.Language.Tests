// Object of cross-app fixture A for the test codeunit 79454 "LT FKX Other App Key Tests" of the main test app
// (tests/al-language/recordref-fieldref/fieldref-value-convert/FvcIntegerIntoDateOtherAppKey.al).
//   54426: a table with a Date field in no key. Cross-app fixture B extends it with a key on that field and with a Date field and a
//          key of its own (FkxXbDateRowExt.al).
table 54426 "LT FKX XA Date Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
