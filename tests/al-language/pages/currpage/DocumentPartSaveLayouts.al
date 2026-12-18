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
            action(ReadLabelLookup)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Description := Rec.Description;
                    Rec.CalcFields("Detail Label");
                    Rec.TestField("Detail Label", 'Existing line');
                    Worker.StoreHeader(Rec, true);
                end;
            }
            action(ReadNonKeyLookup)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Description := Rec.Description;
                    Rec.CalcFields("By Sequence");
                    Rec.TestField("By Sequence", 'Existing line');
                    Worker.StoreHeader(Rec, true);
                end;
            }
            action(ReadSum)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Description := Rec.Description;
                    Rec.CalcFields("Total Sequence");
                    Rec.TestField("Total Sequence", 31);
                    Worker.StoreHeader(Rec, true);
                end;
            }
            action(ReadCount)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Description := Rec.Description;
                    Rec.CalcFields("Detail Count");
                    Rec.TestField("Detail Count", 1);
                    Worker.StoreHeader(Rec, true);
                end;
            }
            action(ReadExist)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Description := Rec.Description;
                    Rec.CalcFields("Has Detail");
                    Rec.TestField("Has Detail", true);
                    Worker.StoreHeader(Rec, true);
                end;
            }
            action(ReadNegatedSum)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Description := Rec.Description;
                    Rec.CalcFields("Negative Sequence");
                    Rec.TestField("Negative Sequence", -31);
                    Worker.StoreHeader(Rec, true);
                end;
            }
            action(ReadTwo)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.CalcFields("Detail Label", "Detail Count");
                    Rec.TestField("Detail Label", 'Existing line');
                    Rec.TestField("Detail Count", 1);
                    Worker.StoreHeader(Rec, true);
                end;
            }
        }
    }

    var
        ShowAdditional: Boolean;
}

// local object: the assignment route of the NoParts Write Document is fixed at compile time.
page 69059 "PAG Doc NoParts Write"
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
            action(AssignLink)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec."Related Code" := 'LINKED';
                    Rec.TestField("Related Code", 'LINKED');
                    Worker.StoreHeader(Rec, false);
                end;
            }
            action(ValidateLink)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Validate("Related Code", 'LINKED');
                    Rec.TestField("Related Code", 'LINKED');
                    Worker.StoreHeader(Rec, false);
                end;
            }
        }
    }
}

// local object: the assignment route of the Linked Write Document is fixed at compile time.
page 69066 "PAG Doc Linked Write"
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
            action(AssignLink)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec."Related Code" := 'LINKED';
                    Rec.TestField("Related Code", 'LINKED');
                    Worker.StoreHeader(Rec, false);
                end;
            }
            action(ValidateLink)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec.Validate("Related Code", 'LINKED');
                    Rec.TestField("Related Code", 'LINKED');
                    Worker.StoreHeader(Rec, false);
                end;
            }
        }
    }
}

// local object: the layout of the Two Cards Document is fixed at compile time.
page 69067 "PAG Doc Two Cards"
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
            part(Details1; "PAG Doc Action Facts")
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

// local object: the layout of the Seven Cards Document is fixed at compile time.
page 69068 "PAG Doc Seven Cards"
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
            part(Details1; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details2; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details3; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details4; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details5; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details6; "PAG Doc Action Facts")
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

// local object: the layout of the Nine Cards Document is fixed at compile time.
page 69069 "PAG Doc Nine Cards"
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
            part(Details1; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details2; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details3; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details4; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details5; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details6; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details7; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Details8; "PAG Doc Action Facts")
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

// local object: the layout of the Only Card Document is fixed at compile time.
page 69074 "PAG Doc Only Card"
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

// local object: the layout of the Three Lists Document is fixed at compile time.
page 69075 "PAG Doc Three Lists"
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
            part(Lines1; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
            part(Lines2; "PAG Doc Action Lines")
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

// local object: the layout of the Hidden Card Document is fixed at compile time.
page 69076 "PAG Doc Hidden Card"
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
                Visible = ShowAdditional;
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
    var
        ShowAdditional: Boolean;
}

// local object: the list property of the Propagation Document is fixed at compile time.
page 69077 "PAG Doc Propagation"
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
                UpdatePropagation = Both;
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

// local object: the list property of the ReadOnly Document is fixed at compile time.
page 69078 "PAG Doc ReadOnly"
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
                Editable = false;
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

// local object: the list property of the Disabled Document is fixed at compile time.
page 69079 "PAG Doc Disabled"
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
                Enabled = false;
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

// local object: the list property of the Sorted Document is fixed at compile time.
page 69085 "PAG Doc Sorted"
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
                SubPageView = sorting(Id);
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

// local object: the non-key target of the Multiple Rows Document is fixed at compile time.
page 69087 "PAG Doc Multiple Rows"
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
                SubPageLink = SequenceNo = field(Id);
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

// local object: vary the OtherPair link or view with the other mixed parts unchanged.
page 69088 "PAG Doc OtherPair"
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
                SubPageLink = Id = field(Id), LinkText = field(Description);
            }
            part(Restricted; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id), LinkText = field(Description), LabelText = const('Absent');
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

// local object: vary the OtherFilter link or view with the other mixed parts unchanged.
page 69089 "PAG Doc OtherFilter"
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
                SubPageLink = SequenceNo = field(Saves), Id = field(Id), LabelText = const('Existing line');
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
                SubPageLink = LabelText = const('Existing line'), Id = field(Id), SequenceNo = field(Saves);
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
                SubPageLink = SequenceNo = const(2), Id = field(Id), LabelText = const('Existing line');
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

// local object: vary the OtherView link or view with the other mixed parts unchanged.
page 69091 "PAG Doc OtherView"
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
                SubPageView = sorting(Id) order(descending);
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

// local object: the layout of the No Cards Document is fixed at compile time.
page 69092 "PAG Doc No Cards"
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
            action(WriteAssigned)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Rec.Description := Rec.Description;
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the insert trigger sets the label observed through the linked part.
table 69093 "PAG Doc Derived Detail"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; LabelText; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        LabelText := 'Derived line';
    end;
}

// local object: isolate SourceTableView on a single list.
page 69094 "PAG Doc SourceView Line"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;
    SourceTableView = sorting(Id);

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

// local object: the part type of the SourceView Document is fixed at compile time.
page 69095 "PAG Doc SourceView"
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
            part(Lines; "PAG Doc SourceView Line")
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

// local object: isolate OnAfterGetRecord on a single list.
page 69096 "PAG Doc AfterGet Line"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Header: Record "PAG Doc Action Header";
    begin
        if Rec.Id <> 0 then
            Header.Get(Rec.Id);
    end;
}

// local object: the part type of the AfterGet Document is fixed at compile time.
page 69097 "PAG Doc AfterGet"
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
            part(Lines; "PAG Doc AfterGet Line")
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

// local object: isolate OnAfterGetCurrRecord on a single list.
page 69098 "PAG Doc AfterCurrent Line"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Header: Record "PAG Doc Action Header";
    begin
        if Rec.Id <> 0 then
            Header.Get(Rec.Id);
    end;
}

// local object: the part type of the AfterCurrent Document is fixed at compile time.
page 69099 "PAG Doc AfterCurrent"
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
            part(Lines; "PAG Doc AfterCurrent Line")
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

// local object: isolate a page extension on a single list.
page 69101 "PAG Doc Extended Line"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

// local object: add a bound field on this list alone.
pageextension 69102 "PAG Doc Part Line Ext" extends "PAG Doc Extended Line"
{
    layout
    {
        addlast(Lines)
        {
            field(SequenceNo; Rec.SequenceNo) { ApplicationArea = All; }
        }
    }
}

// local object: the part type of the Extended Document is fixed at compile time.
page 69103 "PAG Doc Extended"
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
            part(Lines; "PAG Doc Extended Line")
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

// local object: isolate a page event subscriber on a single list.
page 69104 "PAG Doc Subscribed Line"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Header: Record "PAG Doc Action Header";
    begin
        if Rec.Id <> 0 then
            Header.Get(Rec.Id);
    end;
}

// local object: only this list dispatches the subscriber.
codeunit 69105 "PAG Doc Part Read"
{
    [EventSubscriber(ObjectType::Page, Page::"PAG Doc Subscribed Line", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure ReadHeader(var Rec: Record "PAG Doc Action Detail")
    var
        Header: Record "PAG Doc Action Header";
    begin
        if Rec.Id <> 0 then
            Header.Get(Rec.Id);
    end;
}

// local object: the part type of the Subscribed Document is fixed at compile time.
page 69106 "PAG Doc Subscribed"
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
            part(Lines; "PAG Doc Subscribed Line")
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

// local object: isolate an insert trigger on the part table on a single list.
page 69107 "PAG Doc Derived Line"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Derived Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

// local object: the part type of the Derived Document is fixed at compile time.
page 69108 "PAG Doc Derived"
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
            part(Lines; "PAG Doc Derived Line")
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

// local object: commit through a second buffer without calculating or assigning the page field.
codeunit 69109 "PAG Doc Independent Writer"
{
    procedure StoreHeader(var Host: Record "PAG Doc Action Header"; ShowModal: Boolean)
    var
        Writer: Record "PAG Doc Action Header";
        Detail: Record "PAG Doc Action Detail";
        Workspace: Page "PAG Doc Action Modal";
    begin
        Commit();
        if ShowModal then begin
            Detail.SetRange(Id, Host.Id);
            Workspace.SetTableView(Detail);
            Workspace.RunModal();
        end;
        Writer.Get(Host.Id);
        Writer.Description := 'Stored by action';
        Writer.Modify(true);
        Commit();
    end;
}

// local object: isolate a linked list on the original header without the save counter.
page 69118 "PAG Direct Linked Document"
{
    PageType = Document;
    SourceTable = "Action Header Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Links; "PAG Direct Code Part")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }
}

// local object: the triggering action is supplied by a page extension.
pageextension 69119 "PAG Direct Linked Ext" extends "PAG Direct Linked Document"
{
    actions
    {
        addlast(Processing)
        {
            action(CalculateAndWrite)
            {
                trigger OnAction()
                begin
                    Rec.CalcFields("Linked Code");
                    Rec.TestField("Linked Code", 'RELATED');
                    WriteCommittedDescription(Rec.Id);
                end;
            }
        }
    }

    local procedure WriteCommittedDescription(Id: Integer)
    var
        Header: Record "Action Header Row";
    begin
        Header.Get(Id);
        Header.Description := 'Written by action';
        Header.Modify(true);
        Commit();
    end;
}

// local object: expose the Code field from the table read by the lookup.
page 69120 "PAG Direct Code Part"
{
    PageType = ListPart;
    SourceTable = "Action Link Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Code; Rec.Code) { }
            }
        }
    }
}

// local object: isolate the Bound host property or callback on a linked Document.
page 69126 "PAG Doc Host Bound"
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
                field(Linked; Rec."Related Code") { Editable = false; }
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
            action(AssignLink)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Independent Writer";
                begin
                    Rec."Related Code" := 'LINKED';
                    Rec.TestField("Related Code", 'LINKED');
                    Worker.StoreHeader(Rec, false);
                end;
            }
        }
    }
}

// local object: isolate the ReadRow host property or callback on a linked Document.
page 69127 "PAG Doc Host ReadRow"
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
        }
    }

    trigger OnAfterGetRecord()
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        if Rec.Id <> 0 then
            Detail.Get(Rec.Id);
    end;
}

// local object: isolate the ReadCurrent host property or callback on a linked Document.
page 69128 "PAG Doc Host ReadCurrent"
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
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        if Rec.Id <> 0 then
            Detail.Get(Rec.Id);
    end;
}

// local object: isolate the HostView host property or callback on a linked Document.
page 69129 "PAG Doc Host HostView"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    SourceTableView = sorting(Id);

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
        }
    }
}

// local object: isolate the Extension host property or callback on a linked Document.
page 69131 "PAG Doc Host Extension"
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
        }
    }
}

// local object: this extension alone reads the detail in the host row trigger.
pageextension 69132 "PAG Doc Host Read Ext" extends "PAG Doc Host Extension"
{
    trigger OnAfterGetRecord()
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        if Rec.Id <> 0 then
            Detail.Get(Rec.Id);
    end;
}

// local object: isolate the Subscriber host property or callback on a linked Document.
page 69133 "PAG Doc Host Subscriber"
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
        }
    }

    trigger OnAfterGetRecord()
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        if Rec.Id <> 0 then
            Detail.Get(Rec.Id);
    end;
}

// local object: only the subscribed host has this extra read on the page event.
codeunit 69135 "PAG Doc Host Read Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"PAG Doc Host Subscriber", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure ReadDetail(var Rec: Record "PAG Doc Action Header")
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        if Rec.Id <> 0 then
            Detail.Get(Rec.Id);
    end;
}

// local object: a second schema changes names, field numbers and classification while retaining key and trigger behavior.
table 69136 "PAG Alternate Head"
{
    DataClassification = CustomerContent;

    fields
    {
        field(11; Number; Integer) { }
        field(12; Narrative; Text[50]) { }
        field(13; Revisions; Integer) { }
        field(14; "Reference"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("PAG Alternate Line"."Reference" where(Number = field(Number)));
        }
    }

    keys { key(PK; Number) { Clustered = true; } }

    trigger OnModify()
    begin
        Revisions += 1;
    end;
}

table 69137 "PAG Alternate Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(11; Number; Integer) { }
        field(12; "Reference"; Code[20]) { }
        field(13; DisplayText; Text[30]) { }
        field(14; Ranking; Integer) { }
        field(15; RelationText; Text[50]) { }
    }

    keys { key(PK; Number) { Clustered = true; } }
}

page 69138 "PAG Alternate Lines"
{
    PageType = ListPart;
    SourceTable = "PAG Alternate Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(DisplayText; Rec.DisplayText) { }
            }
        }
    }
}

page 69139 "PAG Alternate Document"
{
    PageType = Document;
    SourceTable = "PAG Alternate Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Number; Rec.Number) { }
                field(Narrative; Rec.Narrative) { }
            }
            part(Lines; "PAG Alternate Lines")
            {
                SubPageLink = Number = field(Number);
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
                    Writer: Record "PAG Alternate Head";
                begin
                    Rec.CalcFields("Reference");
                    Rec.TestField("Reference", 'SECOND');
                    Writer.Get(Rec.Number);
                    Writer.Narrative := 'Changed';
                    Writer.Modify(true);
                    Commit();
                end;
            }
        }
    }
}
