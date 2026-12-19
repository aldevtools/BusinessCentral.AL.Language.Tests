// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @depends AL Language XApp A
// A page extension and a page customization of page "LT WD XA Apply", a List page of cross-app fixture A (an app that is not Microsoft's), each add three views that change the layout (modify), with SharedLayout absent, false and true: AL0577 at the layout of the views without SharedLayout and with true, not with false, as on a List page of the System Application (4770) and of the Base Application (4773); no AL0537, the page is a List. Needs cross-app fixture A compiled in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
pageextension 54224 "MNC PM PE74" extends "LT WD XA Apply"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                layout
                {
                    modify("No.") { Visible = false; }
                }
            }
            view(E2)
            {
                SharedLayout = false;
                layout
                {
                    modify("No.") { Visible = false; }
                }
            }
            view(E3)
            {
                SharedLayout = true;
                layout
                {
                    modify("No.") { Visible = false; }
                }
            }
        }
    }
}

pagecustomization "MNC PM PC74" customizes "LT WD XA Apply"
{
    views
    {
        addfirst
        {
            view(C1)
            {
                layout
                {
                    modify("No.") { Visible = false; }
                }
            }
            view(C2)
            {
                SharedLayout = false;
                layout
                {
                    modify("No.") { Visible = false; }
                }
            }
            view(C3)
            {
                SharedLayout = true;
                layout
                {
                    modify("No.") { Visible = false; }
                }
            }
        }
    }
}
