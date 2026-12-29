// Fixtures for OuterFilterMissingLink.al.
enum 53200 "LT OL Kind" { value(0; " ") { } value(1; X) { } value(2; Y) { } }

table 53200 "LT OL Parent"
{
    fields { field(1; No; Code[20]) { } field(2; KI; Integer) { } field(3; KC; Code[10]) { } field(4; Dt; Date) { } field(5; Dc; Decimal) { } }
    keys { key(PK; No) { Clustered = true; } }
}

table 53201 "LT OL Child"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentNo; Code[20]) { }
        field(3; F; Code[10]) { }
        field(11; K1; Integer) { }
        field(12; K2; Code[10]) { }
        field(13; K3; Text[10]) { }
        field(14; K4; Boolean) { }
        field(15; K5; Option) { OptionMembers = " ",X,Y; }
        field(16; K6; Enum "LT OL Kind") { }
        field(17; K7; Date) { }
        field(18; K8; Decimal) { }
        field(19; K9; Guid) { }
        field(20; K10; BigInteger) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 53202 "LT OL Third"
{
    fields
    {
        field(1; Id; Integer) { }
        field(11; K1; Integer) { }
        field(12; K2; Code[10]) { }
        field(13; K3; Text[10]) { }
        field(14; K4; Boolean) { }
        field(15; K5; Option) { OptionMembers = " ",X,Y; }
        field(16; K6; Enum "LT OL Kind") { }
        field(17; K7; Date) { }
        field(18; K8; Decimal) { }
        field(19; K9; Guid) { }
        field(20; K10; BigInteger) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 53203 "LT OL Leaf"
{
    fields { field(1; Id; Integer) { } field(2; KI; Integer) { } field(3; KC; Code[10]) { } field(4; BI; Integer) { } field(5; KB; Code[10]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
