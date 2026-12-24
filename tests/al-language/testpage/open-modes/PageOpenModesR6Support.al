// Scope: in-scope (Cloud)
// Tables, enum and collectors of the PageOpenModesR6*.al probes (al-runner issues 10768, 10776).

table 77000 "P6 Row"
{
    fields { field(1; "No."; Code[20]) { } field(2; Name; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}
table 77001 "P6 Aux"
{
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}
table 77002 "P6 Rel"
{
    fields { field(1; "No."; Code[20]) { } field(2; Ref; Code[20]) { TableRelation = "P6 Aux"; } }
    keys { key(PK; "No.") { Clustered = true; } }
}
enum 77000 "P6 Kind" { value(0; One) { } value(1; Two) { } }
table 77003 "P6 Typed"
{
    fields
    {
        field(1; "No."; Code[20]) { } field(2; Name; Text[30]) { } field(3; FCode; Code[10]) { } field(4; FInt; Integer) { }
        field(5; FBig; BigInteger) { } field(6; FDec; Decimal) { } field(7; FBool; Boolean) { } field(8; FDate; Date) { }
        field(9; FTime; Time) { } field(10; FDT; DateTime) { } field(11; FOpt; Option) { OptionMembers = Alpha,Beta; }
        field(12; FEnum; Enum "P6 Kind") { } field(13; FGuid; Guid) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}
codeunit 77000 "P6 Count"
{
    SingleInstance = true;
    var N: Integer; F: Text;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind(Which: Text) begin F += '[' + Which + ']'; end;
    procedure Finds(): Text begin exit(F); end;
    procedure Reset() begin N := 0; F := ''; end;
}
codeunit 77001 "P6 Log"
{
    SingleInstance = true;
    var Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}
