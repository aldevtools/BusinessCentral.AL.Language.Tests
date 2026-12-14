// Object of cross-app fixture B for the test codeunit 79454 "LT FKX Other App Key Tests" of the main test app
// (tests/al-language/recordref-fieldref/fieldref-value-convert/FvcIntegerIntoDateOtherAppKey.al).
//   54136: extends cross-app fixture A's table 54426 with a key on the Date field D2 of that table, and with a Date field and a key on
//          it.
tableextension 54136 "LT FKX XB Date Row Ext" extends "LT FKX XA Date Row"
{
    fields
    {
        field(54136; "LT FKX XB D"; Date) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(FkxBaseFieldKey; D2) { }
        key(FkxOwnFieldKey; "LT FKX XB D") { }
    }
}
