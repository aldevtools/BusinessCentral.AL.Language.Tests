// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0537 | Declaring views is only supported on pages of type List.
// @expect AL0577 | The view 'E1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// @expect AL0577 | The view 'C1' cannot define layout changes because its property 'SharedLayout' is not set to false.
// A page extension names a Card page and a page customization names a page without PageType, both by their namespace
// qualified names; each adds two views with a layout, SharedLayout absent and false: AL0537 at each `views` keyword and
// AL0577 at the layout of the view without SharedLayout (al-runner issue 12907).
namespace MNC.PageViews;

page 54302 "MNC PV Card"
{
    PageType = Card;
}

page 54303 "MNC PV Absent"
{
}

pageextension 54304 "MNC PV PE02" extends MNC.PageViews."MNC PV Card"
{
    views
    {
        addlast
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

pagecustomization "MNC PV PC02" customizes MNC.PageViews."MNC PV Absent"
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
