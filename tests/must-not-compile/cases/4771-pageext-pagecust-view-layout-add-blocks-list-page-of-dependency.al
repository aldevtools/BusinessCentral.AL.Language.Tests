// @expect AL0577 | The view 'E2' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E3 Quoted' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E7' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E4' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'E6' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C2' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C3 Quoted' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C7' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C4' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C6' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @depends System Application
// A page extension and a page customization of page Languages, a List page of the System Application app, add views with addlast, addafter and addbefore, the addafter and addbefore views anchored on a view of their own added with addfirst (a view with filters only): AL0577 at the layout of the views without SharedLayout, with an empty layout, with a quoted name (the message names the view without the quotes), with `SharedLayout = true` and with `sharedlayout = TRUE` (name and value in other letter case), not at the views with `SharedLayout = false` or `sharedlayout = FALSE`; no AL0537 and no AL0533, as 4770 found with addfirst.
pageextension 54224 "MNC PM PE71" extends Languages
{
    views
    {
        addfirst
        {
            view(E1)
            {
                Filters = where(Code = const('X'));
            }
        }
        addlast
        {
            view(E2)
            {
                layout
                {
                }
            }
            view("E3 Quoted")
            {
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(E7)
            {
                sharedlayout = TRUE;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(E8)
            {
                sharedlayout = FALSE;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
        }
        addafter(E1)
        {
            view(E4)
            {
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
        }
        addbefore(E1)
        {
            view(E5)
            {
                SharedLayout = false;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(E6)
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

pagecustomization "MNC PM PC71" customizes Languages
{
    views
    {
        addfirst
        {
            view(C1)
            {
                Filters = where(Code = const('X'));
            }
        }
        addlast
        {
            view(C2)
            {
                layout
                {
                }
            }
            view("C3 Quoted")
            {
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(C7)
            {
                sharedlayout = TRUE;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(C8)
            {
                sharedlayout = FALSE;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
        }
        addafter(C1)
        {
            view(C4)
            {
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
        }
        addbefore(C1)
        {
            view(C5)
            {
                SharedLayout = false;
                layout
                {
                    modify(Name) { Visible = false; }
                }
            }
            view(C6)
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
