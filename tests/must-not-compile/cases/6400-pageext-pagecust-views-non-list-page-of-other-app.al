// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @depends AL Language XApp A
// A page extension and a page customization of page "XA HSP Doc", a Document page of cross-app fixture A, each add two views
// with a layout, SharedLayout absent and false: AL0537 at each `views` keyword and AL0577 at the layout of the view without
// SharedLayout. A page extension of the CardPart page "XA HSP Part" with an empty add block: AL0537 (al-runner issue 12907).
pageextension 54300 "MNC PV PE00" extends "XA HSP Doc"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                layout { }
            }
            view(E2)
            {
                SharedLayout = false;
                layout { }
            }
        }
    }
}

pagecustomization "MNC PV PC00" customizes "XA HSP Doc"
{
    views
    {
        addlast
        {
            view(C1)
            {
                layout { }
            }
            view(C2)
            {
                SharedLayout = false;
                layout { }
            }
        }
    }
}

pageextension 54301 "MNC PV PE01" extends "XA HSP Part"
{
    views
    {
        addlast { }
    }
}
