// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A page extension and a page customization of page "Customer List", a List page of the Base Application app, each add three views that change the layout (modify), with SharedLayout absent, false and true: AL0577 at the layout of the views without SharedLayout and with true, not with false, as on page Languages of the System Application (4770) and on a page of the same app (4768); no AL0537, the page is a List.
pageextension 54224 "MNC PM PE73" extends "Customer List"
{
    views
    {
        addfirst
        {
            view(E1)
            {
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(E2)
            {
                SharedLayout = false;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(E3)
            {
                SharedLayout = true;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
        }
    }
}

pagecustomization "MNC PM PC73" customizes "Customer List"
{
    views
    {
        addfirst
        {
            view(C1)
            {
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(C2)
            {
                SharedLayout = false;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(C3)
            {
                SharedLayout = true;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
        }
    }
}
