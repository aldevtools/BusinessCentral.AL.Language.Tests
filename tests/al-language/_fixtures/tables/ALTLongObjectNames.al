// Fixtures for record/table-properties/TestLongObjectNames.al.
// The object kinds other than a CDS table for which the compiler accepts a name of more than 30 characters and that have a row in
// AllObj: enum, enumextension, permissionsetextension, and interface from BC 29 on. A controladdin also accepts one and has no row.
enum 70348 "VTL30 ABCDEFGHIJ KLMNOPQRSTUVW"
{
    value(0; A) { }
}

enum 70349 "VTL31 ABCDEFGHIJ KLMNOPQRSTUVWX"
{
    value(0; A) { }
}

enum 70350 "VTLS Shared Prefix ABCDEFGHIJ K One"
{
    value(0; A) { }
}

enum 70351 "VTLS Shared Prefix ABCDEFGHIJ K Two"
{
    value(0; A) { }
}

enum 70352 "VTLC ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc"
{
    Caption = 'Caption of fifty characters for the VTL probe enum';

    value(0; A) { }
}

enum 70353 "VTL99 ABCDEFGHIJ KLMNOPQRS TUVWXYZ abcdefghij klmnopqrs tuvwxyz 0123456789 ABCDEFGHIJ KLMNOPQRS TU"
{
    value(0; A) { }
}

enum 70354 "VTL Base Enum"
{
    Extensible = true;

    value(0; A) { }
}

enumextension 70348 "VTLX ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc" extends "VTL Base Enum"
{
    value(1; B) { }
}

permissionset 70348 "VTL Base Set"
{
    Assignable = true;
}

permissionsetextension 70349 "VTLP ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc" extends "VTL Base Set"
{
}

controladdin "VTLA ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc"
{
    Scripts = 'controladdins/lt-p121.js';
}

interface "VTLI ABCDEFGHIJ KLMNOPQRSTUVWXYZ abc"
{
    procedure A();
}
