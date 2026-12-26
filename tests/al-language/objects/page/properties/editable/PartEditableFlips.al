// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80058 and 80059, pages 80058 to 80084, codeunit 80060 (the tests)
// local object: the host's page type, source table, part page and link, the host's and a group's Editable and Enabled,
//   the part controls' Editable and Enabled, the page mode and which rows the host and the part show are what the tests
//   measure.
// Probe (al-runner issue 10709, review round 2 of al-runner pull request 10732): corpus objects/page/properties/editable/PartEditableMatrix.al
//   measures what a part control's Editable and Enabled say about Editable() and Enabled() of the part's fields on twelve
//   hosts, and flips the host's state one fact at a time only on a Card with a source table and a linked ListPart. This
//   file flips the state on five hosts (a Card with a source table and a linked ListPart, a Document with a source table
//   and a linked ListPart, a Card with a source table and a linked CardPart, a Card and a Document without a source
//   table, each with a ListPart), one fact and two facts at a time:
//     the page: as declared (Base), with Editable = false (HostEdOff), with Editable = true (HostEdOn), the parts inside a
//       group with Editable = true (GrpEdOn), inside a group with Enabled = true (GrpEnOn);
//     the tests: OpenView then the Edit action (EditAction), OpenEdit then the View action (ViewAction), the part on no row
//       (EmptyPart, also with either action), the host on no row (HostNoRow, also with either action, source table only),
//       and on the variants OpenEdit alone (Action).
//   The part controls on every page: Editable = Flag; Enabled = Flag; both = Flag; Editable = false; Enabled = false;
//   Editable = true; no property. Flag is a page variable, false when the page opens; the host actions OpenAll and
//   CloseAll set it. Phase 1 reads with Flag false, phase 2 after OpenAll, phase 3 after CloseAll.
//   Each read writes one row per phase: per part control its name and one letter per value (Y or N): <Quantity Editable()>
//   <Quantity Enabled()><"No." Editable()><"No." Enabled()><Mark Enabled()><TestPart Editable()>. "No." says Editable = false
//   itself; Mark is an action of the part page without properties.
// Result (BC 27.5, 28.5 and 29.0 the same): on every host and page variant, alone and two at a time, the part control's
//   Editable decides Editable() of the part's fields and its Enabled decides Enabled() as on the unflipped host
//   (PartEditableMatrix.al): false reads No, true leaves the field's own answer. Mark reads Enabled() Yes everywhere.
//   The field's own answer follows the flips. In view mode (the View action, with or without the host or the part on no
//   row) and on a page with Editable = false, every field reads Editable() No and TestPart.Editable() No. Editable = true
//   on the page, or a group with Editable = true or Enabled = true, reads as the page as declared. On an empty CardPart,
//   or a CardPart of a host on no row, every field reads Editable() No.
//   Not measured: the Edit action on a page with Editable = false or without a source table. Such a page has no built-in
//   Edit action, and TestPage.Edit().Invoke() raises a NullReferenceException that no AL statement catches (as
//   pages/testpage/TestPageModeSwitchAction_Tests.al says). The observe round shows it on all three versions for the 15
//   tests that do it, so the assert round leaves them out.
// BC versions: 27, 28, 29

table 80058 "LT PEF Line"
{
    Caption = 'LT PEF Line';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
        }
        field(2; Quantity; Decimal)
        {
            Caption = 'Quantity';
        }
        field(3; Head; Code[10])
        {
            Caption = 'Head';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

table 80059 "LT PEF Head"
{
    Caption = 'LT PEF Head';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10])
        {
            Caption = 'No.';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

page 80058 "LT PEF Lines"
{
    ApplicationArea = All;
    Caption = 'LT PEF Lines';
    PageType = ListPart;
    SourceTable = "LT PEF Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;
                Caption = 'Mark';

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 80059 "LT PEF Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PEF Line Card';
    PageType = CardPart;
    SourceTable = "LT PEF Line";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Quantity; Rec.Quantity)
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;
                Caption = 'Mark';

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 80060 "LT PEF CardLnkLP Base"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkLP Base';
    PageType = Card;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80061 "LT PEF CardLnkLP HostEdOff"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkLP HostEdOff';
    PageType = Card;
    SourceTable = "LT PEF Head";
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80062 "LT PEF CardLnkLP HostEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkLP HostEdOn';
    PageType = Card;
    SourceTable = "LT PEF Head";
    Editable = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80063 "LT PEF CardLnkLP GrpEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkLP GrpEdOn';
    PageType = Card;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            group(Parts)
            {
                Editable = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80064 "LT PEF CardLnkLP GrpEnOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkLP GrpEnOn';
    PageType = Card;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            group(Parts)
            {
                Enabled = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80065 "LT PEF DocLnkLP Base"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocLnkLP Base';
    PageType = Document;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80066 "LT PEF DocLnkLP HostEdOff"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocLnkLP HostEdOff';
    PageType = Document;
    SourceTable = "LT PEF Head";
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80067 "LT PEF DocLnkLP HostEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocLnkLP HostEdOn';
    PageType = Document;
    SourceTable = "LT PEF Head";
    Editable = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80068 "LT PEF DocLnkLP GrpEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocLnkLP GrpEdOn';
    PageType = Document;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            group(Parts)
            {
                Editable = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80069 "LT PEF DocLnkLP GrpEnOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocLnkLP GrpEnOn';
    PageType = Document;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            group(Parts)
            {
                Enabled = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80070 "LT PEF CardLnkCP Base"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkCP Base';
    PageType = Card;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80071 "LT PEF CardLnkCP HostEdOff"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkCP HostEdOff';
    PageType = Card;
    SourceTable = "LT PEF Head";
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80072 "LT PEF CardLnkCP HostEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkCP HostEdOn';
    PageType = Card;
    SourceTable = "LT PEF Head";
    Editable = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            part(EdVar; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEF Line Card")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEF Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80073 "LT PEF CardLnkCP GrpEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkCP GrpEdOn';
    PageType = Card;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            group(Parts)
            {
                Editable = true;
                part(EdVar; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(EnLit; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(EdLitTrue; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80074 "LT PEF CardLnkCP GrpEnOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardLnkCP GrpEnOn';
    PageType = Card;
    SourceTable = "LT PEF Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
            group(Parts)
            {
                Enabled = true;
                part(EdVar; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(EnLit; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Enabled = false;
                    SubPageLink = Head = field("No.");
                }
                part(EdLitTrue; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    Editable = true;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEF Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80075 "LT PEF CardNoSrcLP Base"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardNoSrcLP Base';
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80076 "LT PEF CardNoSrcLP HostEdOff"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardNoSrcLP HostEdOff';
    PageType = Card;
    Editable = false;

    layout
    {
        area(Content)
        {
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80077 "LT PEF CardNoSrcLP HostEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardNoSrcLP HostEdOn';
    PageType = Card;
    Editable = true;

    layout
    {
        area(Content)
        {
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80078 "LT PEF CardNoSrcLP GrpEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardNoSrcLP GrpEdOn';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Parts)
            {
                Editable = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80079 "LT PEF CardNoSrcLP GrpEnOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF CardNoSrcLP GrpEnOn';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Parts)
            {
                Enabled = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80080 "LT PEF DocNoSrcLP Base"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocNoSrcLP Base';
    PageType = Document;

    layout
    {
        area(Content)
        {
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80081 "LT PEF DocNoSrcLP HostEdOff"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocNoSrcLP HostEdOff';
    PageType = Document;
    Editable = false;

    layout
    {
        area(Content)
        {
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80082 "LT PEF DocNoSrcLP HostEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocNoSrcLP HostEdOn';
    PageType = Document;
    Editable = true;

    layout
    {
        area(Content)
        {
            part(EdVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EnVar; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EdLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EnLit; "LT PEF Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLitTrue; "LT PEF Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEF Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80083 "LT PEF DocNoSrcLP GrpEdOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocNoSrcLP GrpEdOn';
    PageType = Document;

    layout
    {
        area(Content)
        {
            group(Parts)
            {
                Editable = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

page 80084 "LT PEF DocNoSrcLP GrpEnOn"
{
    ApplicationArea = All;
    Caption = 'LT PEF DocNoSrcLP GrpEnOn';
    PageType = Document;

    layout
    {
        area(Content)
        {
            group(Parts)
            {
                Enabled = true;
                part(EdVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                }
                part(EnVar; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                }
                part(Both; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                }
                part(EdLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                part(EnLit; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Enabled = false;
                }
                part(EdLitTrue; "LT PEF Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                part(Plain; "LT PEF Lines")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenAll)
            {
                ApplicationArea = All;
                Caption = 'OpenAll';

                trigger OnAction()
                begin
                    Flag := true;
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    Flag := false;
                end;
            }
        }
    }

    var
        Flag: Boolean;
}

codeunit 80060 "LT PEF Part Editable Flips"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Line: Record "LT PEF Line";
        Head: Record "LT PEF Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Head."No." := 'H3';
        Head.Insert();
        Line."No." := 'L1';
        Line.Quantity := 8;
        Line.Head := 'H1';
        Line.Insert();
    end;

    local procedure L(Value: Boolean): Text
    begin
        exit(CopyStr(Format(Value), 1, 1));
    end;

    local procedure ReadCardLnkLPBase(var TP: TestPage "LT PEF CardLnkLP Base"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkLPHostEdOff(var TP: TestPage "LT PEF CardLnkLP HostEdOff"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkLPHostEdOn(var TP: TestPage "LT PEF CardLnkLP HostEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkLPGrpEdOn(var TP: TestPage "LT PEF CardLnkLP GrpEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkLPGrpEnOn(var TP: TestPage "LT PEF CardLnkLP GrpEnOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocLnkLPBase(var TP: TestPage "LT PEF DocLnkLP Base"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocLnkLPHostEdOff(var TP: TestPage "LT PEF DocLnkLP HostEdOff"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocLnkLPHostEdOn(var TP: TestPage "LT PEF DocLnkLP HostEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocLnkLPGrpEdOn(var TP: TestPage "LT PEF DocLnkLP GrpEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocLnkLPGrpEnOn(var TP: TestPage "LT PEF DocLnkLP GrpEnOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkCPBase(var TP: TestPage "LT PEF CardLnkCP Base"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkCPHostEdOff(var TP: TestPage "LT PEF CardLnkCP HostEdOff"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkCPHostEdOn(var TP: TestPage "LT PEF CardLnkCP HostEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkCPGrpEdOn(var TP: TestPage "LT PEF CardLnkCP GrpEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkCPGrpEnOn(var TP: TestPage "LT PEF CardLnkCP GrpEnOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardNoSrcLPBase(var TP: TestPage "LT PEF CardNoSrcLP Base"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardNoSrcLPHostEdOff(var TP: TestPage "LT PEF CardNoSrcLP HostEdOff"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardNoSrcLPHostEdOn(var TP: TestPage "LT PEF CardNoSrcLP HostEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardNoSrcLPGrpEdOn(var TP: TestPage "LT PEF CardNoSrcLP GrpEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardNoSrcLPGrpEnOn(var TP: TestPage "LT PEF CardNoSrcLP GrpEnOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocNoSrcLPBase(var TP: TestPage "LT PEF DocNoSrcLP Base"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocNoSrcLPHostEdOff(var TP: TestPage "LT PEF DocNoSrcLP HostEdOff"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocNoSrcLPHostEdOn(var TP: TestPage "LT PEF DocNoSrcLP HostEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocNoSrcLPGrpEdOn(var TP: TestPage "LT PEF DocNoSrcLP GrpEdOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocNoSrcLPGrpEnOn(var TP: TestPage "LT PEF DocNoSrcLP GrpEnOn"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    [Test]
    procedure CardLnkLP_Base_EditAction()
    var
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Base_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Base_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Base_EmptyPartView()
    var
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        TP.View().Invoke();
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Base_EmptyPartEdit()
    var
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H3');
        TP.Edit().Invoke();
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Base_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Base_HostNoRowView()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Base_HostNoRowEdit()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkLP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenView();
        TP.Edit().Invoke();
        ReadCardLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOff_Action()
    var
        TP: TestPage "LT PEF CardLnkLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOff_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOff_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOff_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkLP HostEdOff";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOn_Action()
    var
        TP: TestPage "LT PEF CardLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOn_EditAction()
    var
        TP: TestPage "LT PEF CardLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOn_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOn_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_HostEdOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkLP HostEdOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEdOn_Action()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEdOn_EditAction()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEdOn_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEdOn_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEdOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkLP GrpEdOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEnOn_Action()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEnOn_EditAction()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEnOn_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEnOn_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_GrpEnOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkLP GrpEnOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_EditAction()
    var
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_ViewAction()
    var
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_EmptyPart()
    var
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_EmptyPartView()
    var
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        TP.View().Invoke();
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_EmptyPartEdit()
    var
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H3');
        TP.Edit().Invoke();
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_HostNoRowView()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Base_HostNoRowEdit()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF DocLnkLP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenView();
        TP.Edit().Invoke();
        ReadDocLnkLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOff_Action()
    var
        TP: TestPage "LT PEF DocLnkLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOff_ViewAction()
    var
        TP: TestPage "LT PEF DocLnkLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadDocLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOff_EmptyPart()
    var
        TP: TestPage "LT PEF DocLnkLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadDocLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOff_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF DocLnkLP HostEdOff";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadDocLnkLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOn_Action()
    var
        TP: TestPage "LT PEF DocLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOn_EditAction()
    var
        TP: TestPage "LT PEF DocLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadDocLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOn_ViewAction()
    var
        TP: TestPage "LT PEF DocLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadDocLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOn_EmptyPart()
    var
        TP: TestPage "LT PEF DocLnkLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadDocLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_HostEdOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF DocLnkLP HostEdOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadDocLnkLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEdOn_Action()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEdOn_EditAction()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadDocLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEdOn_ViewAction()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadDocLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEdOn_EmptyPart()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadDocLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEdOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF DocLnkLP GrpEdOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadDocLnkLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEnOn_Action()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEnOn_EditAction()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadDocLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEnOn_ViewAction()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadDocLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEnOn_EmptyPart()
    var
        TP: TestPage "LT PEF DocLnkLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadDocLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_GrpEnOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF DocLnkLP GrpEnOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadDocLnkLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_EditAction()
    var
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_EmptyPartView()
    var
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        TP.View().Invoke();
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_EmptyPartEdit()
    var
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H3');
        TP.Edit().Invoke();
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_HostNoRowView()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Base_HostNoRowEdit()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkCP Base";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenView();
        TP.Edit().Invoke();
        ReadCardLnkCPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOff_Action()
    var
        TP: TestPage "LT PEF CardLnkCP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOff_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkCP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkCPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOff_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkCP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkCPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOff_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkCP HostEdOff";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkCPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOn_Action()
    var
        TP: TestPage "LT PEF CardLnkCP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOn_EditAction()
    var
        TP: TestPage "LT PEF CardLnkCP HostEdOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkCPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOn_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkCP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkCPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOn_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkCP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkCPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_HostEdOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkCP HostEdOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkCPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEdOn_Action()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEdOn_EditAction()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEdOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkCPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEdOn_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkCPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEdOn_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkCPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEdOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkCP GrpEdOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkCPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEnOn_Action()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEnOn_EditAction()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEnOn";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadCardLnkCPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEnOn_ViewAction()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadCardLnkCPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEnOn_EmptyPart()
    var
        TP: TestPage "LT PEF CardLnkCP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadCardLnkCPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_GrpEnOn_HostNoRow()
    var
        Head: Record "LT PEF Head";
        TP: TestPage "LT PEF CardLnkCP GrpEnOn";
    begin
        Seed();
        Head.DeleteAll();
        TP.OpenEdit();
        ReadCardLnkCPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit NNNNYY EdLitTrue NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_Base_ViewAction()
    var
        TP: TestPage "LT PEF CardNoSrcLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardNoSrcLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_Base_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF CardNoSrcLP Base";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadCardNoSrcLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_Base_EmptyPartView()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF CardNoSrcLP Base";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardNoSrcLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_HostEdOff_Action()
    var
        TP: TestPage "LT PEF CardNoSrcLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        ReadCardNoSrcLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_HostEdOff_ViewAction()
    var
        TP: TestPage "LT PEF CardNoSrcLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardNoSrcLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_HostEdOff_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF CardNoSrcLP HostEdOff";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadCardNoSrcLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_HostEdOn_Action()
    var
        TP: TestPage "LT PEF CardNoSrcLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        ReadCardNoSrcLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_HostEdOn_ViewAction()
    var
        TP: TestPage "LT PEF CardNoSrcLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardNoSrcLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_HostEdOn_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF CardNoSrcLP HostEdOn";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadCardNoSrcLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_GrpEdOn_Action()
    var
        TP: TestPage "LT PEF CardNoSrcLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        ReadCardNoSrcLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_GrpEdOn_ViewAction()
    var
        TP: TestPage "LT PEF CardNoSrcLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardNoSrcLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_GrpEdOn_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF CardNoSrcLP GrpEdOn";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadCardNoSrcLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_GrpEnOn_Action()
    var
        TP: TestPage "LT PEF CardNoSrcLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        ReadCardNoSrcLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_GrpEnOn_ViewAction()
    var
        TP: TestPage "LT PEF CardNoSrcLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadCardNoSrcLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_GrpEnOn_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF CardNoSrcLP GrpEnOn";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadCardNoSrcLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardNoSrcLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_Base_ViewAction()
    var
        TP: TestPage "LT PEF DocNoSrcLP Base";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadDocNoSrcLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_Base_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF DocNoSrcLP Base";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadDocNoSrcLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_Base_EmptyPartView()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF DocNoSrcLP Base";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadDocNoSrcLPBase(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPBase(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPBase(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_HostEdOff_Action()
    var
        TP: TestPage "LT PEF DocNoSrcLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        ReadDocNoSrcLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_HostEdOff_ViewAction()
    var
        TP: TestPage "LT PEF DocNoSrcLP HostEdOff";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadDocNoSrcLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_HostEdOff_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF DocNoSrcLP HostEdOff";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadDocNoSrcLPHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_HostEdOn_Action()
    var
        TP: TestPage "LT PEF DocNoSrcLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        ReadDocNoSrcLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_HostEdOn_ViewAction()
    var
        TP: TestPage "LT PEF DocNoSrcLP HostEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadDocNoSrcLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_HostEdOn_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF DocNoSrcLP HostEdOn";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadDocNoSrcLPHostEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPHostEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPHostEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_GrpEdOn_Action()
    var
        TP: TestPage "LT PEF DocNoSrcLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        ReadDocNoSrcLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_GrpEdOn_ViewAction()
    var
        TP: TestPage "LT PEF DocNoSrcLP GrpEdOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadDocNoSrcLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_GrpEdOn_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF DocNoSrcLP GrpEdOn";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadDocNoSrcLPGrpEdOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPGrpEdOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPGrpEdOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_GrpEnOn_Action()
    var
        TP: TestPage "LT PEF DocNoSrcLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        ReadDocNoSrcLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_GrpEnOn_ViewAction()
    var
        TP: TestPage "LT PEF DocNoSrcLP GrpEnOn";
    begin
        Seed();
        TP.OpenEdit();
        TP.View().Invoke();
        ReadDocNoSrcLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN ' +
            'EnLit NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_GrpEnOn_EmptyPart()
    var
        Line: Record "LT PEF Line";
        TP: TestPage "LT PEF DocNoSrcLP GrpEnOn";
    begin
        Seed();
        Line.DeleteAll();
        TP.OpenEdit();
        ReadDocNoSrcLPGrpEnOn(TP, '1');
        TP.OpenAll.Invoke();
        ReadDocNoSrcLPGrpEnOn(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLPGrpEnOn(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY ' +
            'EnLit YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;
}
