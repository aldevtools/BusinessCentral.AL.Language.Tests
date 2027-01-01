// Fixture of OuterFilterSkipLink.al: field K<n> and M<n> = 20 + K<n> have one type per n.
enum 52040 "LT SK Kind" { value(0; " ") { } value(1; X) { } value(2; Y) { } }

table 52040 "LT SK Parent"
{
    fields
    {
        field(1; No; Code[20]) { }
        field(2; K1; Integer) { }
        field(3; K2; Code[10]) { }
        field(4; K3; Text[10]) { }
        field(5; K4; Boolean) { }
        field(6; K5; Option) { OptionMembers = " ",X,Y; }
        field(7; K6; Enum "LT SK Kind") { }
        field(8; K7; Date) { }
        field(9; K8; DateTime) { }
        field(10; K9; Time) { }
        field(11; K10; Duration) { }
        field(12; K11; Decimal) { }
        field(13; K12; Guid) { }
        field(14; K13; BigInteger) { }
        field(15; K14; RecordId) { }
    }
    keys { key(PK; No) { Clustered = true; } }
}

table 52041 "LT SK Child"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentNo; Code[20]) { }
        field(3; F; Code[10]) { }
        field(21; K1; Integer) { }
        field(22; K2; Code[10]) { }
        field(23; K3; Text[10]) { }
        field(24; K4; Boolean) { }
        field(25; K5; Option) { OptionMembers = " ",X,Y; }
        field(26; K6; Enum "LT SK Kind") { }
        field(27; K7; Date) { }
        field(28; K8; DateTime) { }
        field(29; K9; Time) { }
        field(30; K10; Duration) { }
        field(31; K11; Decimal) { }
        field(32; K12; Guid) { }
        field(33; K13; BigInteger) { }
        field(34; K14; RecordId) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 52042 "LT SK Third"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; K1; Integer) { }
        field(3; K2; Code[10]) { }
        field(4; K3; Text[10]) { }
        field(5; K4; Boolean) { }
        field(6; K5; Option) { OptionMembers = " ",X,Y; }
        field(7; K6; Enum "LT SK Kind") { }
        field(8; K7; Date) { }
        field(9; K8; DateTime) { }
        field(10; K9; Time) { }
        field(11; K10; Duration) { }
        field(12; K11; Decimal) { }
        field(13; K12; Guid) { }
        field(14; K13; BigInteger) { }
        field(15; K14; RecordId) { }
        field(21; M1; Integer) { }
        field(22; M2; Code[10]) { }
        field(23; M3; Text[10]) { }
        field(24; M4; Boolean) { }
        field(25; M5; Option) { OptionMembers = " ",X,Y; }
        field(26; M6; Enum "LT SK Kind") { }
        field(27; M7; Date) { }
        field(28; M8; DateTime) { }
        field(29; M9; Time) { }
        field(30; M10; Duration) { }
        field(31; M11; Decimal) { }
        field(32; M12; Guid) { }
        field(33; M13; BigInteger) { }
        field(34; M14; RecordId) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 52043 "LT SK Fourth"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; TId; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
