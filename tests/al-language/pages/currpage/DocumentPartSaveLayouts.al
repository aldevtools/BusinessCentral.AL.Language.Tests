// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: the ListPart reads the same header the action commits.
page 69000 "PAG Doc Header Lines"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Description; Rec.Description) { }
            }
        }
    }
}

// local object: the One Fact Document fixes the part layout and link at compile time.
page 69001 "PAG Doc One Fact"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
            action(RestoreCounter)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                    Previous: Integer;
                begin
                    Previous := Rec.Saves;
                    Rec.Saves := 42;
                    Rec.Saves := Previous;
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the Two Lists Document fixes the part layout and link at compile time.
page 69002 "PAG Doc Two Lists"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
            part(SecondLines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the Other Link Document fixes the part layout and link at compile time.
page 69003 "PAG Doc Other Link"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Saves);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the Header Link Document fixes the part layout and link at compile time.
page 69004 "PAG Doc Header Link"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Header Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the List Only Document fixes the part layout and link at compile time.
page 69005 "PAG Doc List Only"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the unlinked list in the mixed layout has an empty source view.
page 69006 "PAG Doc Empty Lines"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    SourceTableView = where(Id = const(-1));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

// local object: four content lists and eight FactBoxes exercise mixed link kinds and hidden parts together.
page 69007 "PAG Doc Mixed Parts"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
            part(Pair; "PAG Doc Action Lines")
            {
                SubPageLink = SequenceNo = field(Saves), Id = field(Id);
            }
            part(Restricted; "PAG Doc Action Lines")
            {
                SubPageLink = SequenceNo = field(Saves), Id = field(Id), LabelText = const('Absent');
            }
            part(Unlinked; "PAG Doc Empty Lines") { }
        }
        area(FactBoxes)
        {
            part(Sorted; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                SubPageView = sorting(Id);
            }
            part(Filtered; "PAG Doc Action Facts")
            {
                SubPageLink = LabelText = const('Absent'), Id = field(Id), SequenceNo = field(Saves);
            }
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Triple; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id), SequenceNo = field(Saves), LinkText = field(Description);
            }
            part(RestrictedLines; "PAG Doc Action Lines")
            {
                SubPageLink = SequenceNo = const(2), Id = field(Id), LabelText = const('Absent');
            }
            part(HiddenDetails; "PAG Doc Action Facts")
            {
                Visible = ShowAdditional;
                SubPageLink = Id = field(Id);
            }
            part(HiddenLines; "PAG Doc Empty Lines") { Visible = ShowAdditional; }
            part(OtherHiddenLines; "PAG Doc Empty Lines") { Visible = ShowAdditional; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Rec.Description := Rec.Description;
                    Worker.ChangeDocument(Rec, true);
                end;
            }
        }
    }

    var
        ShowAdditional: Boolean;
}
