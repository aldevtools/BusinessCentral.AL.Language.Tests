// Scope: in-scope
// Fixtures of "TlExtension Captions" (tests/al-language/localization/app-xliff/TlExtensionCaptions.al).

pageextension 79950 "TLEC B TwoApps" extends "TLEC TwoApps"
{
    Caption = 'TLEC TwoApps from B';
}

pageextension 79951 "TLEC B LowOnly" extends "TLEC LowOnly"
{
    Caption = 'TLEC LowOnly from B';
}

pageextension 79952 "TLEC B HighOnly" extends "TLEC HighOnly"
{
    layout
    {
        addlast(Content)
        {
            field("TLEC B HighOnly Added"; Rec."No.") { ApplicationArea = All; }
        }
    }
}

pageextension 79953 "TLEC B Three" extends "TLEC Three"
{
    Caption = 'TLEC Three from B';
}

pageextension 79954 "TLEC B OwnExt" extends "TLEC OwnExt"
{
    Caption = 'TLEC OwnExt from B';
}

pageextension 79955 "TLEC B OneApp Caption" extends "TLEC OneApp"
{
    Caption = 'TLEC OneApp from B';
}

pageextension 79956 "TLEC B OneApp Field" extends "TLEC OneApp"
{
    layout
    {
        addlast(Content)
        {
            field("TLEC B OneApp Field Added"; Rec."No.") { ApplicationArea = All; }
        }
    }
}

pageextension 79957 "TLEC B UnitHigh" extends "TLEC UnitHigh"
{
    Caption = 'TLEC UnitHigh from B';
}

pageextension 79958 "TLEC B Part" extends "TLEC Part"
{
    Caption = 'TLEC Part from B';
}

pageextension 79959 "TLEC B Next Error" extends "TLEC Next Error"
{
    Caption = 'TLEC Next Error from B';
}

tableextension 86539 "TLEC B Three Ext" extends "TLEC XA Three Table"
{
    fields
    {
        field(86539; "TLEC B Field"; Integer) { Caption = 'TLEC B field'; }
        field(86639; "TLEC B Second"; Integer) { Caption = 'TLEC B second'; }
    }
}

tableextension 79950 "TLEC B Own Ext" extends "TLEC XA Own Table"
{
    fields
    {
        field(79950; "TLEC B Own Field"; Integer) { Caption = 'TLEC B own field'; }
    }
}

enumextension 86539 "TLEC B Enum Ext" extends "TLEC XA Enum"
{
    value(86539; Two) { Caption = 'TLEC B value caption'; }
}
