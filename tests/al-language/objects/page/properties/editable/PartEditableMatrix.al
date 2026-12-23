// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79804 and 79805, pages 79804 to 79823, page extension 79804, codeunits
//   79804 (a SingleInstance switch) and 79805 (the tests)
// local object: the host's page type, source table, part page and link, the part controls' Editable and Enabled properties,
//   the expressions they hold and the code that sets the variables they read are what the tests measure.
// Probe (al-runner issue 10709, review round 1 of al-runner pull request 10732): what a part control's Editable and Enabled
//   say about TestField.Editable() and Enabled() of a field of the part, and about TestAction.Enabled() of an action of the
//   part, as a matrix:
//     hosts (12): Card or Document x a ListPart or a CardPart x no source table, a source table with unlinked parts, a source
//       table with parts linked by SubPageLink = Head = field("No.");
//     part controls (14 on every host, 13 without a source table): Editable = Flag, = not Locked, = Reason <> '',
//       = Level > 0, = Flag and Second, = Rec.Open (source table only); Enabled = Flag; both = Flag;
//       Enabled = false; Editable = false; Editable = false with Enabled = Flag; Enabled = false with Editable = Flag;
//       Editable = true; no property;
//     what sets the variables (all at once, SetOpen): the OnValidate of a host field the test sets with SetValue, a host
//       action, a host action that passes the value through a procedure of the part page, OnOpenPage, OnAfterGetRecord and
//       OnAfterGetCurrRecord (source table only, from the host row's Open); and OpenView (with OnOpenPage). No page variable
//       shares its name with a field of the source table (the app has no NoImplicitWith: a bare name would bind to the field).
//   The tests whose names do not start with a host's name flip one fact of the pinned layout (Card, source table, linked ListPart; corpus
//   pages/parts/BePartEditableExpr.al) at a time: the parts inside a group with Editable = false, inside a group with
//   Enabled = false, on a page with Editable = false; OpenView then the Edit action, OpenEdit then the View action; the host on
//   no row, a part on no row; a part control a page extension adds (Editable = a variable of the extension) and an action of
//   the extension that sets the base page's variables. Editable = IsOpen() (a call of a host procedure) is measured on a
//   Card with a source table and a linked ListPart and on a Card without a source table, on hosts of its own, so a runner
//   that does not evaluate a call in a control expression can still run the rest. A page extension cannot change Editable or Enabled of an existing
//   part control (neither property is extensible), so that cell does not exist.
//   Each read writes one row per phase: per part control its name and one letter per value (Y or N): <Quantity Editable()>
//   <Quantity Enabled()><"No." Editable()><"No." Enabled()><Mark Enabled()><TestPart Editable()>. "No." says Editable = false
//   itself; Mark is an action of the part page without properties.
//   Corpus PR 2143 (objects/page/properties/editable/PartEditableExprSources.al) measures some of these cells one flip at a time from the
//   reporter's layout (CardLnkLP with the Validate, Action and OnOpen setters, CardNoSrcLP_View); the answers agree.
// Result (BC 27.5, 28.5 and 29.0 the same): the part control's Editable, evaluated at the read, decides Editable() of a
//   field of the part: false reads No, true leaves the field's own answer. Its Enabled decides Enabled() the same way.
//   Neither changes the other read, nor Enabled() of the part's action (Mark reads Yes everywhere). This holds on every
//   host, for every expression and every setter above, and after the Edit or View action, on a host or a part on no row
//   and for a part control a page extension adds. A call in the expression (IsOpen()) keeps the value it had when the page
//   opened (No after OpenAll). A group with Editable = false above the parts makes their fields' Editable() No, a group with
//   Enabled = false their Enabled() No; a page with Editable = false makes Editable() No. Opened with OpenView, a part field
//   reads Editable() No on hosts with a source table; on hosts without one it reads the part control's answer (Yes without
//   the property). TestPart.Editable() reads No in view mode and on a page with Editable = false, else Yes.
// BC versions: 27, 28, 29

table 79804 "LT PEM Line"
{
    Caption = 'LT PEM Line';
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

table 79805 "LT PEM Head"
{
    Caption = 'LT PEM Head';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10])
        {
            Caption = 'No.';
        }
        field(2; Open; Boolean)
        {
            Caption = 'Open';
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

page 79804 "LT PEM Lines"
{
    ApplicationArea = All;
    Caption = 'LT PEM Lines';
    PageType = ListPart;
    SourceTable = "LT PEM Line";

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

    procedure Echo(Value: Boolean): Boolean
    begin
        exit(Value);
    end;
}

page 79805 "LT PEM Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PEM Line Card';
    PageType = CardPart;
    SourceTable = "LT PEM Line";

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

    procedure Echo(Value: Boolean): Boolean
    begin
        exit(Value);
    end;
}

page 79806 "LT PEM Card NoSrc LP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card NoSrc LP';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79807 "LT PEM Card NoSrc CP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card NoSrc CP';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Line Card")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79808 "LT PEM Card Src LP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card Src LP';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EdRec; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79809 "LT PEM Card Src CP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card Src CP';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EdRec; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
            }
            part(EnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Line Card")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79810 "LT PEM Card Lnk LP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card Lnk LP';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdNot; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = not Locked;
                SubPageLink = Head = field("No.");
            }
            part(EdText; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
                SubPageLink = Head = field("No.");
            }
            part(EdInt; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Level > 0;
                SubPageLink = Head = field("No.");
            }
            part(EdAnd; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
                SubPageLink = Head = field("No.");
            }
            part(EdRec; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitEnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLitEdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79811 "LT PEM Card Lnk CP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card Lnk CP';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdNot; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = not Locked;
                SubPageLink = Head = field("No.");
            }
            part(EdText; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
                SubPageLink = Head = field("No.");
            }
            part(EdInt; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Level > 0;
                SubPageLink = Head = field("No.");
            }
            part(EdAnd; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
                SubPageLink = Head = field("No.");
            }
            part(EdRec; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitEnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLitEdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEM Line Card")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79812 "LT PEM Doc NoSrc LP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Doc NoSrc LP';
    PageType = Document;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79813 "LT PEM Doc NoSrc CP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Doc NoSrc CP';
    PageType = Document;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Line Card")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79814 "LT PEM Doc Src LP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Doc Src LP';
    PageType = Document;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EdRec; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79815 "LT PEM Doc Src CP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Doc Src CP';
    PageType = Document;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
            part(EdNot; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
            part(EdText; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
            part(EdInt; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Level > 0;
            }
            part(EdAnd; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
            }
            part(EdRec; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
            }
            part(EnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
            }
            part(Both; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
            }
            part(EnLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
            }
            part(EdLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
            }
            part(EdLitEnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
            }
            part(EnLitEdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
            }
            part(EdLitTrue; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = true;
            }
            part(Plain; "LT PEM Line Card")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79816 "LT PEM Doc Lnk LP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Doc Lnk LP';
    PageType = Document;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdNot; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = not Locked;
                SubPageLink = Head = field("No.");
            }
            part(EdText; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
                SubPageLink = Head = field("No.");
            }
            part(EdInt; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Level > 0;
                SubPageLink = Head = field("No.");
            }
            part(EdAnd; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
                SubPageLink = Head = field("No.");
            }
            part(EdRec; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitEnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLitEdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79817 "LT PEM Doc Lnk CP"
{
    ApplicationArea = All;
    Caption = 'LT PEM Doc Lnk CP';
    PageType = Document;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdNot; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = not Locked;
                SubPageLink = Head = field("No.");
            }
            part(EdText; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
                SubPageLink = Head = field("No.");
            }
            part(EdInt; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Level > 0;
                SubPageLink = Head = field("No.");
            }
            part(EdAnd; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag and Second;
                SubPageLink = Head = field("No.");
            }
            part(EdRec; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Rec.Open;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EdLitEnVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = false;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnLitEdVar; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Enabled = false;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLitTrue; "LT PEM Line Card")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEM Line Card")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

// One-flip variants of the pinned layout (a Card with a source table, its ListParts linked).

page 79818 "LT PEM Grp Ed Off"
{
    ApplicationArea = All;
    Caption = 'LT PEM Grp Ed Off';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            group(Parts)
            {
                Editable = false;
                part(EdVar; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79819 "LT PEM Grp En Off"
{
    ApplicationArea = All;
    Caption = 'LT PEM Grp En Off';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            group(Parts)
            {
                Enabled = false;
                part(EdVar; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EnVar; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(Both; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Editable = Flag;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
                part(EdLit; "LT PEM Lines")
                {
                    ApplicationArea = All;
                    Editable = false;
                    SubPageLink = Head = field("No.");
                }
                part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79820 "LT PEM Host Ed Off"
{
    ApplicationArea = All;
    Caption = 'LT PEM Host Ed Off';
    PageType = Card;
    SourceTable = "LT PEM Head";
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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79821 "LT PEM Card Ext"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card Ext';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(EdVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnVar; "LT PEM Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PEM Lines")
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79822 "LT PEM Card Proc"
{
    ApplicationArea = All;
    Caption = 'LT PEM Card Proc';
    PageType = Card;
    SourceTable = "LT PEM Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(Plain; "LT PEM Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(EdProc; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = IsOpen();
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    trigger OnAfterGetRecord()
    begin
        if Switches.Mode() = 'agr' then
            SetOpen(Rec.Open);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        if Switches.Mode() = 'agcr' then
            SetOpen(Rec.Open);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

page 79823 "LT PEM NoSrc Proc"
{
    ApplicationArea = All;
    Caption = 'LT PEM NoSrc Proc';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        SetOpen(Switch);
                    end;
                }
            }
            part(Plain; "LT PEM Lines")
            {
                ApplicationArea = All;
            }
            part(EdProc; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = IsOpen();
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
                    SetOpen(true);
                end;
            }
            action(CloseAll)
            {
                ApplicationArea = All;
                Caption = 'CloseAll';

                trigger OnAction()
                begin
                    SetOpen(false);
                end;
            }
            action(OpenViaPart)
            {
                ApplicationArea = All;
                Caption = 'OpenViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(true));
                end;
            }
            action(CloseViaPart)
            {
                ApplicationArea = All;
                Caption = 'CloseViaPart';

                trigger OnAction()
                begin
                    SetOpen(CurrPage.Plain.Page.Echo(false));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Switches.Mode() = 'onopen' then
            SetOpen(true);
    end;

    procedure SetOpen(Value: Boolean)
    begin
        Flag := Value;
        Locked := not Value;
        Second := Value;
        if Value then begin
            Reason := 'x';
            Level := 1;
        end else begin
            Reason := '';
            Level := 0;
        end;
    end;

    local procedure IsOpen(): Boolean
    begin
        exit(Flag);
    end;

    var
        Switches: Codeunit "LT PEM Switches";
        Flag: Boolean;
        Locked: Boolean;
        Second: Boolean;
        Switch: Boolean;
        Reason: Text[30];
        Level: Integer;
}

pageextension 79804 "LT PEM Card Ext Ext" extends "LT PEM Card Ext"
{
    layout
    {
        addlast(Content)
        {
            part(ExtEd; "LT PEM Lines")
            {
                ApplicationArea = All;
                Editable = ExtFlag;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(ExtOpen)
            {
                ApplicationArea = All;
                Caption = 'ExtOpen';

                trigger OnAction()
                begin
                    ExtFlag := true;
                end;
            }
            action(ExtClose)
            {
                ApplicationArea = All;
                Caption = 'ExtClose';

                trigger OnAction()
                begin
                    ExtFlag := false;
                end;
            }
            action(BaseOpen)
            {
                ApplicationArea = All;
                Caption = 'BaseOpen';

                trigger OnAction()
                begin
                    SetOpen(true);
                end;
            }
        }
    }

    var
        ExtFlag: Boolean;
}

// What the next host opens with (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord); the tests set it.
codeunit 79804 "LT PEM Switches"
{
    SingleInstance = true;

    var
        ModeValue: Text;

    procedure SetMode(Value: Text)
    begin
        ModeValue := Value;
    end;

    procedure Mode(): Text
    begin
        exit(ModeValue);
    end;
}

codeunit 79805 "LT PEM Part Editable Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Switches: Codeunit "LT PEM Switches";

    local procedure Seed(Mode: Text)
    var
        Line: Record "LT PEM Line";
        Head: Record "LT PEM Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        AddHead('H1', false);
        AddHead('H2', true);
        AddHead('H3', false);
        AddLine('L1', 'H1');
        AddLine('L2', 'H2');
        Switches.SetMode(Mode);
    end;

    local procedure AddHead(No: Code[10]; NewFlag: Boolean)
    var
        Head: Record "LT PEM Head";
    begin
        Head."No." := No;
        Head.Open := NewFlag;
        Head.Insert();
    end;

    local procedure AddLine(No: Code[20]; HeadNo: Code[10])
    var
        Line: Record "LT PEM Line";
    begin
        Line."No." := No;
        Line.Quantity := 8;
        Line.Head := HeadNo;
        Line.Insert();
    end;

    local procedure L(Value: Boolean): Text
    begin
        exit(CopyStr(Format(Value), 1, 1));
    end;

    local procedure ReadCardNoSrcLP(var TP: TestPage "LT PEM Card NoSrc LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardNoSrcCP(var TP: TestPage "LT PEM Card NoSrc CP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardSrcLP(var TP: TestPage "LT PEM Card Src LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardSrcCP(var TP: TestPage "LT PEM Card Src CP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkLP(var TP: TestPage "LT PEM Card Lnk LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardLnkCP(var TP: TestPage "LT PEM Card Lnk CP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocNoSrcLP(var TP: TestPage "LT PEM Doc NoSrc LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocNoSrcCP(var TP: TestPage "LT PEM Doc NoSrc CP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocSrcLP(var TP: TestPage "LT PEM Doc Src LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocSrcCP(var TP: TestPage "LT PEM Doc Src CP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocLnkLP(var TP: TestPage "LT PEM Doc Lnk LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDocLnkCP(var TP: TestPage "LT PEM Doc Lnk CP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EdNot ' + L(TP.EdNot.Quantity.Editable()) + L(TP.EdNot.Quantity.Enabled()) + L(TP.EdNot."No.".Editable()) + L(TP.EdNot."No.".Enabled()) + L(TP.EdNot.Mark.Enabled()) + L(TP.EdNot.Editable());
        Row += ' EdText ' + L(TP.EdText.Quantity.Editable()) + L(TP.EdText.Quantity.Enabled()) + L(TP.EdText."No.".Editable()) + L(TP.EdText."No.".Enabled()) + L(TP.EdText.Mark.Enabled()) + L(TP.EdText.Editable());
        Row += ' EdInt ' + L(TP.EdInt.Quantity.Editable()) + L(TP.EdInt.Quantity.Enabled()) + L(TP.EdInt."No.".Editable()) + L(TP.EdInt."No.".Enabled()) + L(TP.EdInt.Mark.Enabled()) + L(TP.EdInt.Editable());
        Row += ' EdAnd ' + L(TP.EdAnd.Quantity.Editable()) + L(TP.EdAnd.Quantity.Enabled()) + L(TP.EdAnd."No.".Editable()) + L(TP.EdAnd."No.".Enabled()) + L(TP.EdAnd.Mark.Enabled()) + L(TP.EdAnd.Editable());
        Row += ' EdRec ' + L(TP.EdRec.Quantity.Editable()) + L(TP.EdRec.Quantity.Enabled()) + L(TP.EdRec."No.".Editable()) + L(TP.EdRec."No.".Enabled()) + L(TP.EdRec.Mark.Enabled()) + L(TP.EdRec.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EnLit ' + L(TP.EnLit.Quantity.Editable()) + L(TP.EnLit.Quantity.Enabled()) + L(TP.EnLit."No.".Editable()) + L(TP.EnLit."No.".Enabled()) + L(TP.EnLit.Mark.Enabled()) + L(TP.EnLit.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' EdLitEnVar ' + L(TP.EdLitEnVar.Quantity.Editable()) + L(TP.EdLitEnVar.Quantity.Enabled()) + L(TP.EdLitEnVar."No.".Editable()) + L(TP.EdLitEnVar."No.".Enabled()) + L(TP.EdLitEnVar.Mark.Enabled()) + L(TP.EdLitEnVar.Editable());
        Row += ' EnLitEdVar ' + L(TP.EnLitEdVar.Quantity.Editable()) + L(TP.EnLitEdVar.Quantity.Enabled()) + L(TP.EnLitEdVar."No.".Editable()) + L(TP.EnLitEdVar."No.".Enabled()) + L(TP.EnLitEdVar.Mark.Enabled()) + L(TP.EnLitEdVar.Editable());
        Row += ' EdLitTrue ' + L(TP.EdLitTrue.Quantity.Editable()) + L(TP.EdLitTrue.Quantity.Enabled()) + L(TP.EdLitTrue."No.".Editable()) + L(TP.EdLitTrue."No.".Enabled()) + L(TP.EdLitTrue.Mark.Enabled()) + L(TP.EdLitTrue.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    [Test]
    procedure CardNoSrcLP_Validate()
    var
        TP: TestPage "LT PEM Card NoSrc LP";
    begin
        Seed('');
        TP.OpenEdit();
        ReadCardNoSrcLP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadCardNoSrcLP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadCardNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_Action()
    var
        TP: TestPage "LT PEM Card NoSrc LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenAll.Invoke();
        ReadCardNoSrcLP(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_PartProc()
    var
        TP: TestPage "LT PEM Card NoSrc LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenViaPart.Invoke();
        ReadCardNoSrcLP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadCardNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_OnOpen()
    var
        TP: TestPage "LT PEM Card NoSrc LP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        ReadCardNoSrcLP(TP, '1');
        TP.CloseAll.Invoke();
        ReadCardNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_View()
    var
        TP: TestPage "LT PEM Card NoSrc LP";
    begin
        Seed('');
        TP.OpenView();
        ReadCardNoSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot YYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EnVar YNNNYN Both NNNNYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcLP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Card NoSrc LP";
    begin
        Seed('onopen');
        TP.OpenView();
        ReadCardNoSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYN EdNot YYNYYN EdText YYNYYN EdInt YYNYYN EdAnd YYNYYN EnVar YYNYYN Both YYNYYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar YNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcCP_Validate()
    var
        TP: TestPage "LT PEM Card NoSrc CP";
    begin
        Seed('');
        TP.OpenEdit();
        ReadCardNoSrcCP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadCardNoSrcCP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadCardNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcCP_Action()
    var
        TP: TestPage "LT PEM Card NoSrc CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenAll.Invoke();
        ReadCardNoSrcCP(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcCP_PartProc()
    var
        TP: TestPage "LT PEM Card NoSrc CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenViaPart.Invoke();
        ReadCardNoSrcCP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadCardNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcCP_OnOpen()
    var
        TP: TestPage "LT PEM Card NoSrc CP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        ReadCardNoSrcCP(TP, '1');
        TP.CloseAll.Invoke();
        ReadCardNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcCP_View()
    var
        TP: TestPage "LT PEM Card NoSrc CP";
    begin
        Seed('');
        TP.OpenView();
        ReadCardNoSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot YYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EnVar YNNNYN Both NNNNYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardNoSrcCP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Card NoSrc CP";
    begin
        Seed('onopen');
        TP.OpenView();
        ReadCardNoSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYN EdNot YYNYYN EdText YYNYYN EdInt YYNYYN EdAnd YYNYYN EnVar YYNYYN Both YYNYYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar YNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_Validate()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadCardSrcLP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadCardSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_Action()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadCardSrcLP(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_PartProc()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadCardSrcLP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadCardSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_OnOpen()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '1');
        TP.CloseAll.Invoke();
        ReadCardSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_View()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '1');
        TP.GoToKey('H2');
        ReadCardSrcLP(TP, '2');
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcLP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '1');
        TP.GoToKey('H2');
        ReadCardSrcLP(TP, '2');
        TP.GoToKey('H1');
        ReadCardSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_Validate()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadCardSrcCP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadCardSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_Action()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadCardSrcCP(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_PartProc()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadCardSrcCP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadCardSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_OnOpen()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '1');
        TP.CloseAll.Invoke();
        ReadCardSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_View()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '1');
        TP.GoToKey('H2');
        ReadCardSrcCP(TP, '2');
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardSrcCP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Card Src CP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '1');
        TP.GoToKey('H2');
        ReadCardSrcCP(TP, '2');
        TP.GoToKey('H1');
        ReadCardSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Validate()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadCardLnkLP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadCardLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_Action()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadCardLnkLP(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_PartProc()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadCardLnkLP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadCardLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_OnOpen()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '1');
        TP.CloseAll.Invoke();
        ReadCardLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_View()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '1');
        TP.GoToKey('H2');
        ReadCardLnkLP(TP, '2');
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkLP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '1');
        TP.GoToKey('H2');
        ReadCardLnkLP(TP, '2');
        TP.GoToKey('H1');
        ReadCardLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Validate()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadCardLnkCP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadCardLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_Action()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadCardLnkCP(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_PartProc()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadCardLnkCP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadCardLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_OnOpen()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '1');
        TP.CloseAll.Invoke();
        ReadCardLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_View()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '1');
        TP.GoToKey('H2');
        ReadCardLnkCP(TP, '2');
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnkCP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Card Lnk CP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '1');
        TP.GoToKey('H2');
        ReadCardLnkCP(TP, '2');
        TP.GoToKey('H1');
        ReadCardLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_Validate()
    var
        TP: TestPage "LT PEM Doc NoSrc LP";
    begin
        Seed('');
        TP.OpenEdit();
        ReadDocNoSrcLP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadDocNoSrcLP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadDocNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_Action()
    var
        TP: TestPage "LT PEM Doc NoSrc LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenAll.Invoke();
        ReadDocNoSrcLP(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_PartProc()
    var
        TP: TestPage "LT PEM Doc NoSrc LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenViaPart.Invoke();
        ReadDocNoSrcLP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadDocNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_OnOpen()
    var
        TP: TestPage "LT PEM Doc NoSrc LP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        ReadDocNoSrcLP(TP, '1');
        TP.CloseAll.Invoke();
        ReadDocNoSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_View()
    var
        TP: TestPage "LT PEM Doc NoSrc LP";
    begin
        Seed('');
        TP.OpenView();
        ReadDocNoSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot YYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EnVar YNNNYN Both NNNNYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcLP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Doc NoSrc LP";
    begin
        Seed('onopen');
        TP.OpenView();
        ReadDocNoSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYN EdNot YYNYYN EdText YYNYYN EdInt YYNYYN EdAnd YYNYYN EnVar YYNYYN Both YYNYYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar YNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcCP_Validate()
    var
        TP: TestPage "LT PEM Doc NoSrc CP";
    begin
        Seed('');
        TP.OpenEdit();
        ReadDocNoSrcCP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadDocNoSrcCP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadDocNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcCP_Action()
    var
        TP: TestPage "LT PEM Doc NoSrc CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenAll.Invoke();
        ReadDocNoSrcCP(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcCP_PartProc()
    var
        TP: TestPage "LT PEM Doc NoSrc CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.OpenViaPart.Invoke();
        ReadDocNoSrcCP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadDocNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcCP_OnOpen()
    var
        TP: TestPage "LT PEM Doc NoSrc CP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        ReadDocNoSrcCP(TP, '1');
        TP.CloseAll.Invoke();
        ReadDocNoSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EnVar YYNYYY Both YYNYYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EnVar YNNNYY Both NNNNYY ' +
            'EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcCP_View()
    var
        TP: TestPage "LT PEM Doc NoSrc CP";
    begin
        Seed('');
        TP.OpenView();
        ReadDocNoSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot YYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EnVar YNNNYN Both NNNNYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocNoSrcCP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Doc NoSrc CP";
    begin
        Seed('onopen');
        TP.OpenView();
        ReadDocNoSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYN EdNot YYNYYN EdText YYNYYN EdInt YYNYYN EdAnd YYNYYN EnVar YYNYYN Both YYNYYN ' +
            'EnLit YNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar YNNNYN EdLitTrue YYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_Validate()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadDocSrcLP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadDocSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_Action()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadDocSrcLP(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_PartProc()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadDocSrcLP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadDocSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_OnOpen()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '1');
        TP.CloseAll.Invoke();
        ReadDocSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_View()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '1');
        TP.GoToKey('H2');
        ReadDocSrcLP(TP, '2');
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcLP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Doc Src LP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '1');
        TP.GoToKey('H2');
        ReadDocSrcLP(TP, '2');
        TP.GoToKey('H1');
        ReadDocSrcLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_Validate()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadDocSrcCP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadDocSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_Action()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadDocSrcCP(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_PartProc()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadDocSrcCP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadDocSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_OnOpen()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '1');
        TP.CloseAll.Invoke();
        ReadDocSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_View()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '1');
        TP.GoToKey('H2');
        ReadDocSrcCP(TP, '2');
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocSrcCP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Doc Src CP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '1');
        TP.GoToKey('H2');
        ReadDocSrcCP(TP, '2');
        TP.GoToKey('H1');
        ReadDocSrcCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Validate()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadDocLnkLP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadDocLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_Action()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadDocLnkLP(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_PartProc()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadDocLnkLP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadDocLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_OnOpen()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '1');
        TP.CloseAll.Invoke();
        ReadDocLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_View()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '1');
        TP.GoToKey('H2');
        ReadDocLnkLP(TP, '2');
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkLP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Doc Lnk LP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '1');
        TP.GoToKey('H2');
        ReadDocLnkLP(TP, '2');
        TP.GoToKey('H1');
        ReadDocLnkLP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_Validate()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadDocLnkCP(TP, '2');
        TP.SwitchField.SetValue(false);
        ReadDocLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot YYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_Action()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenAll.Invoke();
        ReadDocLnkCP(TP, '2');
        TP.CloseAll.Invoke();
        ReadDocLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_PartProc()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.OpenViaPart.Invoke();
        ReadDocLnkCP(TP, '2');
        TP.CloseViaPart.Invoke();
        ReadDocLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_OnOpen()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('onopen');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '1');
        TP.CloseAll.Invoke();
        ReadDocLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec NYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_View()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NNNNYN ' +
            'Both NNNNYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NNNNYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_ViewOnOpen()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('onopen');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EdNot NYNYYN EdText NYNYYN EdInt NYNYYN EdAnd NYNYYN EdRec NYNYYN EnVar NYNYYN ' +
            'Both NYNYYN EnLit NNNNYN EdLit NYNYYN EdLitEnVar NYNYYN EnLitEdVar NNNNYN EdLitTrue NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_AfterGetRecord()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('agr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '1');
        TP.GoToKey('H2');
        ReadDocLnkCP(TP, '2');
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure DocLnkCP_AfterGetCurrRecord()
    var
        TP: TestPage "LT PEM Doc Lnk CP";
    begin
        Seed('agcr');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '1');
        TP.GoToKey('H2');
        ReadDocLnkCP(TP, '2');
        TP.GoToKey('H1');
        ReadDocLnkCP(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EdNot YYNYYY EdText YYNYYY EdInt YYNYYY EdAnd YYNYYY EdRec YYNYYY EnVar YYNYYY ' +
            'Both YYNYYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NYNYYY EnLitEdVar YNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EdNot NYNYYY EdText NYNYYY EdInt NYNYYY EdAnd NYNYYY EdRec NYNYYY EnVar YNNNYY ' +
            'Both NNNNYY EnLit YNNNYY EdLit NYNYYY EdLitEnVar NNNNYY EnLitEdVar NNNNYY EdLitTrue YYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    local procedure ReadPinned(var TP: TestPage "LT PEM Card Lnk LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadUnlinked(var TP: TestPage "LT PEM Card Src LP"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadGrpEdOff(var TP: TestPage "LT PEM Grp Ed Off"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadGrpEnOff(var TP: TestPage "LT PEM Grp En Off"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadHostEdOff(var TP: TestPage "LT PEM Host Ed Off"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardExt(var TP: TestPage "LT PEM Card Ext"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdVar ' + L(TP.EdVar.Quantity.Editable()) + L(TP.EdVar.Quantity.Enabled()) + L(TP.EdVar."No.".Editable()) + L(TP.EdVar."No.".Enabled()) + L(TP.EdVar.Mark.Enabled()) + L(TP.EdVar.Editable());
        Row += ' EnVar ' + L(TP.EnVar.Quantity.Editable()) + L(TP.EnVar.Quantity.Enabled()) + L(TP.EnVar."No.".Editable()) + L(TP.EnVar."No.".Enabled()) + L(TP.EnVar.Mark.Enabled()) + L(TP.EnVar.Editable());
        Row += ' Both ' + L(TP.Both.Quantity.Editable()) + L(TP.Both.Quantity.Enabled()) + L(TP.Both."No.".Editable()) + L(TP.Both."No.".Enabled()) + L(TP.Both.Mark.Enabled()) + L(TP.Both.Editable());
        Row += ' EdLit ' + L(TP.EdLit.Quantity.Editable()) + L(TP.EdLit.Quantity.Enabled()) + L(TP.EdLit."No.".Editable()) + L(TP.EdLit."No.".Enabled()) + L(TP.EdLit.Mark.Enabled()) + L(TP.EdLit.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Row += ' ExtEd ' + L(TP.ExtEd.Quantity.Editable()) + L(TP.ExtEd.Quantity.Enabled()) + L(TP.ExtEd."No.".Editable()) + L(TP.ExtEd."No.".Enabled()) + L(TP.ExtEd.Mark.Enabled()) + L(TP.ExtEd.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadCardProc(var TP: TestPage "LT PEM Card Proc"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdProc ' + L(TP.EdProc.Quantity.Editable()) + L(TP.EdProc.Quantity.Enabled()) + L(TP.EdProc."No.".Editable()) + L(TP.EdProc."No.".Enabled()) + L(TP.EdProc.Mark.Enabled()) + L(TP.EdProc.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadNoSrcProc(var TP: TestPage "LT PEM NoSrc Proc"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'EdProc ' + L(TP.EdProc.Quantity.Editable()) + L(TP.EdProc.Quantity.Enabled()) + L(TP.EdProc."No.".Editable()) + L(TP.EdProc."No.".Enabled()) + L(TP.EdProc.Mark.Enabled()) + L(TP.EdProc.Editable());
        Row += ' Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable());
        Observer.Observe(Phase, Row);
    end;

    [Test]
    procedure GrpEdOff_Action()
    var
        TP: TestPage "LT PEM Grp Ed Off";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadGrpEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadGrpEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadGrpEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY Plain NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar NYNYYY Both NYNYYY EdLit NYNYYY Plain NYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar NNNNYY Both NNNNYY EdLit NYNYYY Plain NYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure GrpEnOff_Action()
    var
        TP: TestPage "LT PEM Grp En Off";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadGrpEnOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadGrpEnOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadGrpEnOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NNNNYY EnVar YNNNYY Both NNNNYY EdLit NNNNYY Plain YNNNYY');
        Observer.Expect('2', 'EdVar YNNNYY EnVar YNNNYY Both YNNNYY EdLit NNNNYY Plain YNNNYY');
        Observer.Expect('3', 'EdVar NNNNYY EnVar YNNNYY Both NNNNYY EdLit NNNNYY Plain YNNNYY');
        Observer.Verify();
    end;

    [Test]
    procedure HostEdOff_Action()
    var
        TP: TestPage "LT PEM Host Ed Off";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadHostEdOff(TP, '1');
        TP.OpenAll.Invoke();
        ReadHostEdOff(TP, '2');
        TP.CloseAll.Invoke();
        ReadHostEdOff(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure Pinned_OpenViewThenEdit()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        TP.Edit().Invoke();
        ReadPinned(TP, '1');
        TP.OpenAll.Invoke();
        ReadPinned(TP, '2');
        TP.CloseAll.Invoke();
        ReadPinned(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure Pinned_OpenEditThenView()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        TP.View().Invoke();
        ReadPinned(TP, '1');
        TP.OpenAll.Invoke();
        ReadPinned(TP, '2');
        TP.CloseAll.Invoke();
        ReadPinned(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN Plain NYNYYN');
        Observer.Expect('2', 'EdVar NYNYYN EnVar NYNYYN Both NYNYYN EdLit NYNYYN Plain NYNYYN');
        Observer.Expect('3', 'EdVar NYNYYN EnVar NNNNYN Both NNNNYN EdLit NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure Pinned_PartOnNoRow()
    var
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H3');
        ReadPinned(TP, '1');
        TP.OpenAll.Invoke();
        ReadPinned(TP, '2');
        TP.CloseAll.Invoke();
        ReadPinned(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure Pinned_HostOnNoRow()
    var
        Head: Record "LT PEM Head";
        TP: TestPage "LT PEM Card Lnk LP";
    begin
        Seed('');
        Head.DeleteAll();
        TP.OpenEdit();
        ReadPinned(TP, '1');
        TP.OpenAll.Invoke();
        ReadPinned(TP, '2');
        TP.CloseAll.Invoke();
        ReadPinned(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure Unlinked_HostOnNoRow()
    var
        Head: Record "LT PEM Head";
        TP: TestPage "LT PEM Card Src LP";
    begin
        Seed('');
        Head.DeleteAll();
        TP.OpenEdit();
        ReadUnlinked(TP, '1');
        TP.OpenAll.Invoke();
        ReadUnlinked(TP, '2');
        TP.CloseAll.Invoke();
        ReadUnlinked(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardProc_Action()
    var
        TP: TestPage "LT PEM Card Proc";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardProc(TP, '1');
        TP.OpenAll.Invoke();
        ReadCardProc(TP, '2');
        TP.CloseAll.Invoke();
        ReadCardProc(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdProc NYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdProc NYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdProc NYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure CardProc_View()
    var
        TP: TestPage "LT PEM Card Proc";
    begin
        Seed('');
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCardProc(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdProc NYNYYN Plain NYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure NoSrcProc_Action()
    var
        TP: TestPage "LT PEM NoSrc Proc";
    begin
        Seed('');
        TP.OpenEdit();
        ReadNoSrcProc(TP, '1');
        TP.OpenAll.Invoke();
        ReadNoSrcProc(TP, '2');
        TP.CloseAll.Invoke();
        ReadNoSrcProc(TP, '3');
        TP.Close();
        Observer.Expect('1', 'EdProc NYNYYY Plain YYNYYY');
        Observer.Expect('2', 'EdProc NYNYYY Plain YYNYYY');
        Observer.Expect('3', 'EdProc NYNYYY Plain YYNYYY');
        Observer.Verify();
    end;

    [Test]
    procedure NoSrcProc_View()
    var
        TP: TestPage "LT PEM NoSrc Proc";
    begin
        Seed('');
        TP.OpenView();
        ReadNoSrcProc(TP, '1');
        TP.Close();
        Observer.Expect('1', 'EdProc NYNYYN Plain YYNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure Extension_Actions()
    var
        TP: TestPage "LT PEM Card Ext";
    begin
        Seed('');
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCardExt(TP, '1');
        TP.ExtOpen.Invoke();
        ReadCardExt(TP, '2');
        TP.BaseOpen.Invoke();
        ReadCardExt(TP, '3');
        TP.ExtClose.Invoke();
        ReadCardExt(TP, '4');
        TP.Close();
        Observer.Expect('1', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY ExtEd NYNYYY');
        Observer.Expect('2', 'EdVar NYNYYY EnVar YNNNYY Both NNNNYY EdLit NYNYYY Plain YYNYYY ExtEd YYNYYY');
        Observer.Expect('3', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY Plain YYNYYY ExtEd YYNYYY');
        Observer.Expect('4', 'EdVar YYNYYY EnVar YYNYYY Both YYNYYY EdLit NYNYYY Plain YYNYYY ExtEd NYNYYY');
        Observer.Verify();
    end;
}
