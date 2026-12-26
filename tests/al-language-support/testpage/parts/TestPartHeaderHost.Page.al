// A host WITH a source table for the TestPart surface suite (codeunit 60346): an edit of its
// field leaves the host record unsaved when the test next calls the part.
// local object: the host's unsaved record at the moment the test calls the part is under test.
page 67901 "ALT TestPart Header Host"
{
    PageType = Card;
    SourceTable = "OKP Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Descr; Rec.Descr)
            {
                ApplicationArea = All;
            }
            part(Lines; "ALT TestPart Lines")
            {
                ApplicationArea = All;
            }
        }
    }
}
