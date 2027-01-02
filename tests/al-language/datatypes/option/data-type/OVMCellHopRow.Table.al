// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
table 89123 "OVM Cell Hop Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Opt; Option) { OptionMembers = First,Second,Third; }
    }
    keys { key(PK; Id) { Clustered = true; } }

    procedure Hop(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell Hop Pub";
    begin
        P.PlainEvent(Value, Mode, Seen);
    end;
}
