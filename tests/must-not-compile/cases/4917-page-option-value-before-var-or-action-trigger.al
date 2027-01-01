// @expect AL0169 | The option value 'Sideways' is not valid
// @expect AL0169 | The option value 'Sideways' is not valid
// The control of 4656 (al-runner issue 10375): PageType = Sideways among page 1's properties, before its var section, and Gesture = Sideways in page 2's action before its trigger: AL0169 at each value. Master 0896 holds an invalid Gesture on an action without a trigger, and 0313 an invalid PageType with the full text, which BC 27 does not give.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same codes; BC 27's AL0169 text ends at 'is not valid', so the case holds the start the three share.
page 51937 "MNC LP4917 P1"
{
    PageType = Sideways;

    var
        X: Integer;
}

page 51938 "MNC LP4917 P2"
{
    actions
    {
        area(Processing)
        {
            action(A)
            {
                Gesture = Sideways;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}
