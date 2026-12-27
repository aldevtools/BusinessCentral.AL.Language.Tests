// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: used by test codeunit 97263 (RXRvwRequestTests.Codeunit.al); tables RX Rvw Row and RX Rvw Kid of RxRvwFixtures.al; layouts
//   RxRvwReq01 - RxRvwReq07
// Facts: a top item on RX Rvw Row, below it one item on RX Rvw Kid and an item on Integer with Number 1; each report adds one form of
//   request page code (al-runner issue 6924). Every Word layout holds only static text with rgba(1,2,3,1), rgba(4,5,6,0.5),
//   rgba(7, 8, 9, 1.0) and rgb(1, 2, 3).
// BC versions: 27 - 29

// local object: a request page field with OnValidate; the declaration of the report is what the tests check.
report 97263 "RX Rvw RQ Validate"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwReq01.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Shown; Shown)
                {
                    ApplicationArea = All;
                    Caption = 'Shown';

                    trigger OnValidate()
                    begin
                        Error('OnValidate ran');
                    end;
                }
            }
        }
    }

    var
        Shown: Boolean;
}

// local object: a request page field with OnLookup; the declaration of the report is what the tests check.
report 97264 "RX Rvw RQ Lookup"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwReq02.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Shown; Shown)
                {
                    ApplicationArea = All;
                    Caption = 'Shown';

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Error('OnLookup ran');
                    end;
                }
            }
        }
    }

    var
        Shown: Boolean;
}

// local object: a request page field with OnAssistEdit; the declaration of the report is what the tests check.
report 97265 "RX Rvw RQ AssistEdit"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwReq03.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Shown; Shown)
                {
                    ApplicationArea = All;
                    Caption = 'Shown';

                    trigger OnAssistEdit()
                    begin
                        Error('OnAssistEdit ran');
                    end;
                }
            }
        }
    }

    var
        Shown: Boolean;
}

// local object: a request page field with OnDrillDown; the declaration of the report is what the tests check.
report 97266 "RX Rvw RQ DrillDown"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwReq04.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Shown; Shown)
                {
                    ApplicationArea = All;
                    Caption = 'Shown';

                    trigger OnDrillDown()
                    begin
                        Error('OnDrillDown ran');
                    end;
                }
            }
        }
    }

    var
        Shown: Boolean;
}

// local object: a request page action with OnAction; the declaration of the report is what the tests check.
report 97267 "RX Rvw RQ Action"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwReq05.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    requestpage
    {
        actions
        {
            area(Processing)
            {
                action(Probe)
                {
                    ApplicationArea = All;
                    Caption = 'Probe';

                    trigger OnAction()
                    begin
                        Error('OnAction ran');
                    end;
                }
            }
        }
    }

    var
        Shown: Boolean;
}

// local object: a request page with SourceTable and OnOpenPage; the declaration of the report is what the tests check.
report 97268 "RX Rvw RQ Source"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwReq06.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    requestpage
    {
        SourceTable = "RX Rvw Row";

        trigger OnOpenPage()
        begin
            Shown := true;
        end;
    }

    var
        Shown: Boolean;
}

// local object: a request page with SourceTable and no trigger; the declaration of the report is what the tests check.
report 97269 "RX Rvw RQ SourceOnly"
{
    UsageCategory = None;
    DefaultLayout = Word;
    WordLayout = './reports/html-email-body/RxRvwReq07.docx';

    dataset
    {
        dataitem(Head; "RX Rvw Row")
        {
            column(HeadCol; Id) { }
            dataitem(Line; "RX Rvw Kid")
            {
                DataItemLink = Ref = field(Id);
                column(A1; Id) { }
            }
            dataitem(Note; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(NoteCol; Number) { }
            }
        }
    }

    requestpage
    {
        SourceTable = "RX Rvw Row";
    }

    var
        Shown: Boolean;
}
