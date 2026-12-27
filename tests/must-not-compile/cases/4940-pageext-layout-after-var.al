// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a pageextension object, the expected section order is: layout, actions, views, analysisviews. Metadata sections must appear before var declarations, triggers, and procedures.
// A page extension whose layout section comes right after its var section (al-runner issue 10466): AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4941.
table 58756 "MNC SO4940 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

page 58757 "MNC SO4940 P"
{
    PageType = List;
    SourceTable = "MNC SO4940 T";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
            }
        }
    }
}

pageextension 58758 "MNC SO4940 X" extends "MNC SO4940 P"
{
    var
        X: Integer;

    layout
    {
        addlast(Content)
        {
            field(Flag; Rec.Flag) { }
        }
    }
}
