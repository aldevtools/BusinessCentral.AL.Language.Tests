// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-visible-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-hidevalue-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 82000, pages 82001 to 82053, codeunits 82090 to 82092
// Probe (al-runner issues 9694 and 9695): a control expression (Visible, Editable, Enabled, HideValue) with an arithmetic operator.
//   The AL compiler accepts it; the client compiles the expression again when the page opens, with a grammar that has no
//   binary arithmetic.
// Probe: written against a local BC 29.1.57326.57497 container; every literal asserted below is what that container produced.
//   Other BC versions are checked by the corpus CI matrix.
// Facts:
//   - BC 29 (CI 29.0, local 29.1): Visible of a field control with a binary arithmetic operator (div, /, mod, *, +, a binary -; with
//     or without parentheses, between two arithmetic terms, on literals only, + of a Text field): the page opens, the row shows
//     and saves, nothing raises (also a division by zero), and the TestPage reads Visible Yes on a Card, whatever the value of
//     the expression, and No in the repeater of a List page and of a ListPart on a Card. On a Card: a control directly in the
//     content area or in a group, after OpenView, OpenEdit, OpenNew, a Trap of Page.Run and in a ModalPageHandler of
//     Page.RunModal. The tests of these cells end in From29.
//   - BC 27 and 28 (`#else`): every open of such a page fails with the Expression:Parse error an Editable with arithmetic
//     gives (below), Visible included, but earlier: after OnInit and OnOpenPage, before OnAfterGetRecord (page 82053), and
//     also on an empty table (VisibleDivZero_CardGroupNoRow). A Page.RunModal fails before its handler runs, so the two
//     RunModal cells exist on 29 only.
//   - A unary minus (-Rec."Entry No." > 0) and a negative literal (Rec."Entry No." < -1) are no arithmetic for this rule: the
//     expression is evaluated, like a comparison without an operator (Visible No on a Card for a false one).
//   - A comparison without arithmetic is evaluated at the open, on an empty Rec: Yes or No by its value, on a Card and in a List
//     repeater, also next to a control whose Visible has arithmetic on the same page.
//   - The Visible of a group and of an action with arithmetic: the field in the group and the action read Visible Yes.
//   - Editable or Enabled of a field control, and Enabled of an action, with a binary arithmetic operator: OpenEdit raises
//     "Error compiling dynamic control expression: '<expression>' at index '<n>'. The error is: Expected the following
//     character: )." (code Expression:Parse) on a Card, in a List repeater, and at the host's OpenEdit for a ListPart's control.
//     OpenView, OpenNew and a Trap of Page.Run raise the same. The error comes after OnInit, OnOpenPage, OnAfterGetRecord and
//     OnAfterGetCurrRecord of the first row; OnClosePage does not run.
//     The quoted expression is BC's rewrite: Rec. dropped, a page variable named p<page id>p<page id><name>, a space inside
//     each parenthesis. Without parentheses the text ends "End of expression expected.". A unary minus and a negative literal
//     open, and the expression is evaluated.
//   - Visible with arithmetic does not change the triggers on BC 29: OnInit, OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord,
//     and again for GoToKey, then OnClosePage.
//   - The quoted text of a literal-only expression keeps its spacing on 27 and 28: '(1 + 1) = 3' at index '3'.
//   - HideValue with arithmetic: the page opens and GoToKey runs; reading the control's Value raises the same error.
// Not measured: the operators a place has no cell for. The cells by place: a field directly on a Card or in a group there,
//   Visible and Editable with every operator, Enabled with div, + and * only; a field in a List page's repeater, Visible with
//   div and + only, Editable with div only, Enabled with + only; an action of a Card, Enabled and Visible with + only; a group's
//   Visible, a ListPart's Visible and Editable, and HideValue, with div only. Every other operator in each of these places is
//   not measured (for example `Editable = (Rec."Entry No." * 2) > 0` in a List repeater). Nor are a Worksheet or another page
//   type, a nested group, a field bound to a variable, a page extension's control, page triggers other than those of pages
//   82052 and 82053, and routes other than those named in the facts.
// local object: the control expressions and the page shapes are under test.
// BC versions: 29.1 (local) and the corpus CI matrix: 27.5, 28.5, 29.0. Version-gated tests use `#if BC29PLUS` / `#else`.

table 82000 "CEA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Description; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// The shape of al-runner issue 9694: the field controls directly in the content area.
page 82001 "CEA V Div Zero Direct"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            field(Description; Rec.Description)
            {
                ApplicationArea = All;
                Visible = (Rec."Entry No." div Zero) >= 0;
            }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82002 "CEA V Div Zero"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div Zero) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82003 "CEA V Slash Zero"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." / Zero) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82004 "CEA V Div False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div One) < 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82005 "CEA V Div True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82006 "CEA V Plus False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." + One) < 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82007 "CEA V Minus False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." - One) > 100;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82008 "CEA V Times False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." * One) < 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82009 "CEA V Mod False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." mod One) > 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82010 "CEA V Negate False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = -Rec."Entry No." > 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82011 "CEA V No Paren False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." + One < 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82012 "CEA V Two Terms False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." + One) < (Rec."Entry No." - One);
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82013 "CEA V Literals False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (1 + 1) = 3;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82014 "CEA V Text Plus False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec.Description + 'x') = '';
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82015 "CEA V Neg Literal False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." < -1;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82016 "CEA V Plain False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." < Zero;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82017 "CEA V Plain True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." >= Zero;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82018 "CEA V Mixed"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." >= Zero;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div One) < 0;
                }
                field(Note; Rec.Note)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." < Zero;
                }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82019 "CEA V Group Div Zero"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Visible = (Rec."Entry No." div Zero) >= 0;
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82020 "CEA L Div Zero"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div Zero) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82021 "CEA L Div True"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82022 "CEA L Plus True"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." + One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82023 "CEA L Plain True"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." >= Zero;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82024 "CEA L Plain False"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." < Zero;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82025 "CEA L Mixed"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note)
                {
                    ApplicationArea = All;
                    Visible = Rec."Entry No." >= Zero;
                }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82026 "CEA LP Div True"
{
    PageType = ListPart;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82027 "CEA LP Host"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "CEA LP Div True")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82030 "CEA E Div Zero"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." div Zero) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82031 "CEA E Div True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82032 "CEA E Slash Zero"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." / Zero) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82033 "CEA E Plus True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." + One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82034 "CEA E Minus True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." - One) < 100;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82035 "CEA E Times True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." * One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82036 "CEA E Mod True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." mod One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82037 "CEA E Negate True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = -Rec."Entry No." <= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82038 "CEA E No Paren True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = Rec."Entry No." + One > 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82039 "CEA E Text Plus True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec.Description + 'x') <> '';
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82041 "CEA E Neg Literal True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = Rec."Entry No." > -1;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82042 "CEA E Plain True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = Rec."Entry No." >= Zero;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82043 "CEA N Div Zero"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = (Rec."Entry No." div Zero) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82044 "CEA N Plus True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = (Rec."Entry No." + One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82045 "CEA N Times True"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = (Rec."Entry No." * One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82046 "CEA H Div False"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    HideValue = (Rec."Entry No." div One) < 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82048 "CEA LE Div True"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82049 "CEA LN Plus True"
{
    PageType = List;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Enabled = (Rec."Entry No." + One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82050 "CEA LPE Div True"
{
    PageType = ListPart;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82051 "CEA LPE Host"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "CEA LPE Div True")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82040 "CEA V Action Plus"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                Caption = 'Go';
                Visible = (Rec."Entry No." + One) < 0;

                trigger OnAction()
                begin
                    Rec.Note := 'GO';
                end;
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

page 82047 "CEA N Action Plus"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                Caption = 'Go';
                Enabled = (Rec."Entry No." + One) >= 0;

                trigger OnAction()
                begin
                    Rec.Note := 'GO';
                end;
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
    end;

    var
        Zero: Integer;
        One: Integer;
}

// The triggers around the client compile: Editable fails the open, Visible does not.
page 82052 "CEA E Div Logged"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = (Rec."Entry No." div One) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('OnAfterGetCurrRecord');
    end;

    trigger OnClosePage()
    begin
        Log.Add('OnClosePage');
    end;

    var
        Log: Codeunit "CEA Log";
        Zero: Integer;
        One: Integer;
}

page 82053 "CEA V Div Logged"
{
    PageType = Card;
    SourceTable = "CEA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = (Rec."Entry No." div Zero) >= 0;
                }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        One := 1;
        Log.Add('OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('OnOpenPage');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('OnAfterGetRecord');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('OnAfterGetCurrRecord');
    end;

    trigger OnClosePage()
    begin
        Log.Add('OnClosePage');
    end;

    var
        Log: Codeunit "CEA Log";
        Zero: Integer;
        One: Integer;
}

// The log of the triggers of pages 82052 and 82053.
codeunit 82092 "CEA Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ',';
        Entries += Entry;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

// Opens the issue's page and the group page by Page.RunModal and Page.Run, with the row as the record.
codeunit 82091 "CEA Opener"
{
    procedure RunModalDirect(EntryNo: Integer)
    var
        Row: Record "CEA Row";
    begin
        Row.Get(EntryNo);
        Page.RunModal(Page::"CEA V Div Zero Direct", Row);
    end;

    procedure RunModalGroup(EntryNo: Integer)
    var
        Row: Record "CEA Row";
    begin
        Row.Get(EntryNo);
        Page.RunModal(Page::"CEA V Div Zero", Row);
    end;

    procedure RunGroup(EntryNo: Integer)
    var
        Row: Record "CEA Row";
    begin
        Row.Get(EntryNo);
        Page.Run(Page::"CEA V Div Zero", Row);
    end;

    procedure RunEditable(EntryNo: Integer)
    var
        Row: Record "CEA Row";
    begin
        Row.Get(EntryNo);
        Page.Run(Page::"CEA E Div True", Row);
    end;
}

codeunit 82090 "CEA Arithmetic Expr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Shown: Text;

    [Test]
    procedure VisibleDivZero_CardDirect_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Zero Direct";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82001p82001Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivZero_CardDirect_OpenEdit_ReadsYesAndSavesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Zero Direct";
        Row: Record "CEA Row";
    begin
        Initialize();
#if BC29PLUS
        P.OpenEdit();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        Observer.Observe('editable', Format(P.Description.Editable()));
        P.Description.SetValue('D2');
        P.Note.SetValue('N2');
        P.Close();
        Row.Get(1);
        Observer.Observe('stored', Row.Description + '/' + Row.Note);
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('stored', 'D2/N2');
        Observer.Verify();
#else
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82001p82001Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

#if BC29PLUS
    [Test]
    [HandlerFunctions('DirectHandler')]
    procedure VisibleDivZero_CardDirect_RunModal_ReadsYesAndSaves()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CEA Row";
        Opener: Codeunit "CEA Opener";
    begin
        Initialize();
        Opener.RunModalDirect(1);
        Observer.Observe('shown', Shown);
        Row.Get(1);
        Observer.Observe('stored', Row.Description + '/' + Row.Note);
        Observer.Expect('shown', 'D1/Yes');
        Observer.Expect('stored', 'D1/N2');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure VisibleDivZero_CardGroup_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Zero";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82002p82002Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivZero_CardGroup_OpenEdit_ReadsYesAndSavesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Zero";
        Row: Record "CEA Row";
    begin
        Initialize();
#if BC29PLUS
        P.OpenEdit();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        Observer.Observe('editable', Format(P.Description.Editable()));
        P.Description.SetValue('D2');
        P.Note.SetValue('N2');
        P.Close();
        Row.Get(1);
        Observer.Observe('stored', Row.Description + '/' + Row.Note);
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('stored', 'D2/N2');
        Observer.Verify();
#else
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82002p82002Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivZero_CardGroup_OpenNew_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Zero";
    begin
        Initialize();
#if BC29PLUS
        P.OpenNew();
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenNew();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82002p82002Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

#if BC29PLUS
    [Test]
    [HandlerFunctions('GroupHandler')]
    procedure VisibleDivZero_CardGroup_RunModal_ReadsYesAndSaves()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CEA Row";
        Opener: Codeunit "CEA Opener";
    begin
        Initialize();
        Opener.RunModalGroup(1);
        Observer.Observe('shown', Shown);
        Row.Get(1);
        Observer.Observe('stored', Row.Description + '/' + Row.Note);
        Observer.Expect('shown', 'D1/Yes');
        Observer.Expect('stored', 'D1/N2');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure VisibleDivZero_CardGroup_TrapPageRun_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Zero";
        Opener: Codeunit "CEA Opener";
    begin
        Initialize();
#if BC29PLUS
        P.Trap();
        Opener.RunGroup(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        P.Trap();
        asserterror Opener.RunGroup(1);
        Observer.ObserveError('run');
        Observer.Expect('run|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82002p82002Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('run|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleSlashZero_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Slash Zero";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." / p82003p82003Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82004p82004One ) < 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivTrue_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div True";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82005p82005One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisiblePlusFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Plus False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82006p82006One ) < 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleMinusFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Minus False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." - p82007p82007One ) > 100'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleTimesFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Times False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." * p82008p82008One ) < 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleModFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Mod False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." mod p82009p82009One ) > 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleNegateFalse_Card_OpenView_ReadsNo()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Negate False";
    begin
        Initialize();
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure VisibleNoParenFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V No Paren False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''"Entry No." + p82011p82011One < 0'' at index ''12''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleTwoTermsFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Two Terms False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82012p82012One ) < ( "Entry No." - p82012p82012One )'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleLiteralsFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Literals False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''(1 + 1) = 3'' at index ''3''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleTextPlusFalse_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Text Plus False";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( Description + ''x'' ) = '''''' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleNegLiteralFalse_Card_OpenView_ReadsNo()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Neg Literal False";
    begin
        Initialize();
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure VisiblePlainFalse_Card_OpenView_ReadsNo()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Plain False";
    begin
        Initialize();
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure VisiblePlainTrue_Card_OpenView_ReadsYes()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Plain True";
    begin
        Initialize();
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure VisibleMixed_Card_OpenView_PlainEvaluatedArithmeticYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Mixed";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('entry-visible', Format(P."Entry No.".Visible()));
        Observer.Observe('description-visible', Format(P.Description.Visible()));
        Observer.Observe('note-visible', Format(P.Note.Visible()));
        P.Close();
        Observer.Expect('entry-visible', 'Yes');
        Observer.Expect('description-visible', 'Yes');
        Observer.Expect('note-visible', 'No');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82018p82018One ) < 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleGroupDivZero_Card_OpenView_FieldReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Group Div Zero";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82019p82019Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleActionPlus_Card_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Action Plus";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('action-visible', Format(P.Go.Visible()));
        Observer.Observe('action-enabled', Format(P.Go.Enabled()));
        P.Close();
        Observer.Expect('action-visible', 'Yes');
        Observer.Expect('action-enabled', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82040p82040One ) < 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivZero_ListRepeater_OpenView_ReadsNoFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA L Div Zero";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82020p82020Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivTrue_ListRepeater_OpenView_ReadsNoFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA L Div True";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82021p82021One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisiblePlusTrue_ListRepeater_OpenView_ReadsNoFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA L Plus True";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82022p82022One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisiblePlainTrue_ListRepeater_OpenView_ReadsYes()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA L Plain True";
    begin
        Initialize();
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure VisiblePlainFalse_ListRepeater_OpenView_ReadsNo()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA L Plain False";
    begin
        Initialize();
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure VisibleDivZero_ListRepeater_OpenEdit_ReadsNoFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA L Div Zero";
    begin
        Initialize();
#if BC29PLUS
        P.OpenEdit();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
#else
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82020p82020Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleMixed_ListRepeater_OpenView_PlainEvaluatedArithmeticNoFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA L Mixed";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('description-visible', Format(P.Description.Visible()));
        Observer.Observe('note-visible', Format(P.Note.Visible()));
        P.Close();
        Observer.Expect('description-visible', 'No');
        Observer.Expect('note-visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82025p82025One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure VisibleDivTrue_ListPartOnCard_OpenView_ReadsNoFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA LP Host";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('value', P.Lines.Description.Value());
        Observer.Observe('visible', Format(P.Lines.Description.Visible()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('visible', 'No');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82026p82026One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure EditableDivZero_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Div Zero";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82030p82030Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableDivTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Div True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82031p82031One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableSlashZero_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Slash Zero";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." / p82032p82032Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditablePlusTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Plus True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82033p82033One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableMinusTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Minus True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." - p82034p82034One ) < 100'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableTimesTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Times True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." * p82035p82035One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableModTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Mod True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." mod p82036p82036One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableNegateTrue_Card_OpenEdit_OpensEvaluated()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Negate True";
    begin
        Initialize();
        P.OpenEdit();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('editable', Format(P.Description.Editable()));
        Observer.Observe('enabled', Format(P.Description.Enabled()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('enabled', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure EditableNoParenTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E No Paren True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''"Entry No." + p82038p82038One > 0'' at index ''12''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableTextPlusTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Text Plus True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( Description + ''x'' ) <> '''''' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableNegLiteralTrue_Card_OpenEdit_OpensEvaluated()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Neg Literal True";
    begin
        Initialize();
        P.OpenEdit();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('editable', Format(P.Description.Editable()));
        Observer.Observe('enabled', Format(P.Description.Enabled()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('enabled', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure EditablePlainTrue_Card_OpenEdit_OpensEvaluated()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Plain True";
    begin
        Initialize();
        P.OpenEdit();
        P.GoToKey(1);
        Observer.Observe('value', P.Description.Value());
        Observer.Observe('editable', Format(P.Description.Editable()));
        Observer.Observe('enabled', Format(P.Description.Enabled()));
        P.Close();
        Observer.Expect('value', 'D1');
        Observer.Expect('editable', 'Yes');
        Observer.Expect('enabled', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure EnabledDivZero_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA N Div Zero";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82043p82043Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EnabledPlusTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA N Plus True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82044p82044One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EnabledTimesTrue_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA N Times True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." * p82045p82045One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure HideValueDivFalse_Card_OpenEdit_ValueReadRaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA H Div False";
    begin
        Initialize();
        P.OpenEdit();
        P.GoToKey(1);
        Observer.Observe('at-key', 'Yes');
        asserterror Observer.Observe('value', P.Description.Value());
        Observer.ObserveError('value');
        P.Close();
        Observer.Expect('at-key', 'Yes');
        Observer.Expect('value|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82046p82046One ) < 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('value|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableDivTrue_ListRepeater_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA LE Div True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82048p82048One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EnabledPlusTrue_ListRepeater_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA LN Plus True";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82049p82049One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableDivTrue_ListPartOnCard_OpenEdit_HostRaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA LPE Host";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82050p82050One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EnabledActionPlus_Card_OpenEdit_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA N Action Plus";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." + p82047p82047One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableDivTrue_CardLogged_OpenEdit_RaisesAfterFirstRowTriggers()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Div Logged";
        Log: Codeunit "CEA Log";
    begin
        Initialize();
        asserterror P.OpenEdit();
        Observer.ObserveError('open');
        Observer.Observe('log', Log.Take());
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82052p82052One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Expect('log', 'OnInit,OnOpenPage,OnAfterGetRecord,OnAfterGetCurrRecord');
        Observer.Verify();
    end;

    [Test]
    procedure VisibleDivZero_CardLogged_OpenView_ReadsYesTriggersAsUsualFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Logged";
        Log: Codeunit "CEA Log";
    begin
        Initialize();
#if BC29PLUS
        P.OpenView();
        P.GoToKey(1);
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('visible', 'Yes');
        Observer.Expect('log', 'OnInit,OnOpenPage,OnAfterGetRecord,OnAfterGetCurrRecord,OnAfterGetRecord,OnAfterGetCurrRecord,OnClosePage');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Observe('log', Log.Take());
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82053p82053Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Expect('log', 'OnInit,OnOpenPage');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure EditableDivTrue_Card_OpenView_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Div True";
    begin
        Initialize();
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82031p82031One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableDivTrue_Card_OpenNew_RaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Div True";
    begin
        Initialize();
        asserterror P.OpenNew();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82031p82031One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure EditableDivTrue_Card_TrapPageRun_PageRunRaisesParseError()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA E Div True";
        Opener: Codeunit "CEA Opener";
    begin
        Initialize();
        P.Trap();
        asserterror Opener.RunEditable(1);
        Observer.ObserveError('run');
        Observer.Expect('run|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82031p82031One ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('run|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [Test]
    procedure VisibleDivZero_CardGroupNoRow_OpenView_ReadsYesFrom29()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "CEA V Div Zero";
        Row: Record "CEA Row";
    begin
        Initialize();
        Row.DeleteAll();
        Commit();
#if BC29PLUS
        P.OpenView();
        Observer.Observe('visible', Format(P.Description.Visible()));
        P.Close();
        Observer.Expect('visible', 'Yes');
        Observer.Verify();
#else
        asserterror P.OpenView();
        Observer.ObserveError('open');
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( "Entry No." div p82002p82002Zero ) >= 0'' at index ''14''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
#endif
    end;

    [ModalPageHandler]
    procedure DirectHandler(var P: TestPage "CEA V Div Zero Direct")
    begin
        Shown := P.Description.Value() + '/' + Format(P.Description.Visible());
        P.Note.SetValue('N2');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure GroupHandler(var P: TestPage "CEA V Div Zero")
    begin
        Shown := P.Description.Value() + '/' + Format(P.Description.Visible());
        P.Note.SetValue('N2');
        P.OK().Invoke();
    end;

    local procedure Initialize()
    var
        Row: Record "CEA Row";
        Log: Codeunit "CEA Log";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Description := 'D1';
        Row.Note := 'N1';
        Row.Insert();
        Shown := '';
        Log.Take();
        Commit();
    end;
}
