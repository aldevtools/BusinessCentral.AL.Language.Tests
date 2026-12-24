// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
table 83164 "OVM Cell Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Opt; Option) { OptionMembers = First,Second,Third; }
        field(3; OptCap; Option) { OptionMembers = First,Second,Third; OptionCaption = 'One,Two,Three'; }
        field(4; SameCap; Option) { OptionMembers = First,Second,Third; OptionCaption = 'First,Second,Third'; }
        field(5; ModCap; Option) { OptionMembers = First,Second,Third; }
    }
    keys { key(PK; Id) { Clustered = true; } }

    var
        GlobalV: Option First,Second,Third;

    // The one chain cell with a table procedure as the caller: its own global variable, raised directly.
    procedure RaiseGlobal(Write: Integer): Text
    var
        MP: Codeunit "OVM Cell MP";
        Seen: Text;
    begin
        GlobalV := GlobalV::Second;
        MP.E1(GlobalV, Write, Seen);
        exit(Seen + ' after=' + Format(GlobalV) + '/' + Format(GlobalV, 0, 2));
    end;
}
