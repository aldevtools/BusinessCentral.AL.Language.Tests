// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 89920, pages 89920 to 89936, test codeunit 89940
// Probe (al-runner issue 12096): which other page shapes fail to open with a control expression written with `xor`.
// Result: opening raises Expression:Parse for a field's Editable written with xor on every shape here; a field with no
//   ApplicationArea raises on BC 27.5 only (from 28 it is not on the page). On all three versions it also raises for
//   an action's Enabled, on an action with an OnAction trigger.
// Not measured: a field's Visible, Enabled and HideValue on these shapes (ControlExpressionXor.al measures the first shape of each).
// See also: ControlExpressionXor.al (codeunit 89785), the same expression on the first Card shape, per property.
// local object: the shape of the page is what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

table 89920 "PGC XorShape Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 89920 "PGC XorShape NoArea"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89921 "PGC XorShape Basic"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = Basic; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89922 "PGC XorShape NoActions"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89923 "PGC XorShape TwoActions"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
            action(Other)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89924 "PGC XorShape View"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89925 "PGC XorShape New"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89926 "PGC XorShape Source"
{
    PageType = Card;
    SourceTable = "PGC XorShape Row";

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89927 "PGC XorShape Document"
{
    PageType = Document;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89928 "PGC XorShape Group"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89929 "PGC XorShape Repeater"
{
    PageType = List;
    SourceTable = "PGC XorShape Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89930 "PGC XorShape Literal"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor true; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89931 "PGC XorShape Nested"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = (VarA xor VarB) and VarA; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89932 "PGC XorShape Reversed"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarB xor VarA; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89933 "PGC XorShape BothTrue"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
        VarB := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89934 "PGC XorShape NoOpen"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89935 "PGC XorShape Second"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = VarA xor VarB; Enabled = VarA or VarB; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 89936 "PGC XorShape ActionEnabled"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Both)
            {
                ApplicationArea = All;
                Enabled = VarA xor VarB;

                trigger OnAction()
                begin
                    VarB := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

codeunit 89940 "PGC XorShape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    // CLAIM: with xor on a field with no ApplicationArea, BC 27 raises Expression:Parse at open; from 28 the field is not on the page.
    procedure XorShape_NoArea_OpenEdit_RaisesBefore28FieldNotFoundFrom28()
    var
        P: TestPage "PGC XorShape NoArea";
    begin
        Initialize();
        if not TryOpenNoArea(P) then
            Observer.ObserveError('open')
        else begin
            if not TryReadNoArea(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
#if BC28PLUS // from BC 28 a field with no ApplicationArea is not on the page, so its expression is not compiled
        Observer.Expect('read|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('read|code', 'TestFieldNotFound');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89920p89920VarA xor p89920p89920VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadNoArea(var P: TestPage "PGC XorShape NoArea")
    begin
        Observer.Observe('open', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenNoArea(var P: TestPage "PGC XorShape NoArea")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a field with ApplicationArea = Basic.
    procedure XorShape_Basic_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Basic";
    begin
        Initialize();
        if not TryOpenBasic(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89921p89921VarA xor p89921p89921VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenBasic(var P: TestPage "PGC XorShape Basic")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a page with no action.
    procedure XorShape_NoActions_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape NoActions";
    begin
        Initialize();
        if not TryOpenNoActions(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89922p89922VarA xor p89922p89922VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenNoActions(var P: TestPage "PGC XorShape NoActions")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a page with two actions.
    procedure XorShape_TwoActions_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape TwoActions";
    begin
        Initialize();
        if not TryOpenTwoActions(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89923p89923VarA xor p89923p89923VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenTwoActions(var P: TestPage "PGC XorShape TwoActions")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: OpenView raises Expression:Parse for xor in a control expression.
    procedure XorShape_View_OpenView_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape View";
    begin
        Initialize();
        if not TryOpenView(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89924p89924VarA xor p89924p89924VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenView(var P: TestPage "PGC XorShape View")
    begin
        P.OpenView();
    end;

    [Test]
    // CLAIM: OpenNew raises Expression:Parse for xor in a control expression.
    procedure XorShape_New_OpenNew_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape New";
    begin
        Initialize();
        if not TryOpenNew(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89925p89925VarA xor p89925p89925VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenNew(var P: TestPage "PGC XorShape New")
    begin
        P.OpenNew();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a Card with a source table.
    procedure XorShape_Source_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Source";
    begin
        Initialize();
        if not TryOpenSource(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89926p89926VarA xor p89926p89926VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenSource(var P: TestPage "PGC XorShape Source")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a Document page.
    procedure XorShape_Document_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Document";
    begin
        Initialize();
        if not TryOpenDocument(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89927p89927VarA xor p89927p89927VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenDocument(var P: TestPage "PGC XorShape Document")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a field in a group.
    procedure XorShape_Group_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Group";
    begin
        Initialize();
        if not TryOpenGroup(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89928p89928VarA xor p89928p89928VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenGroup(var P: TestPage "PGC XorShape Group")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a field in a List repeater.
    procedure XorShape_Repeater_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Repeater";
    begin
        Initialize();
        if not TryOpenRepeater(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89929p89929VarA xor p89929p89929VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenRepeater(var P: TestPage "PGC XorShape Repeater")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: xor with a literal operand.
    procedure XorShape_Literal_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Literal";
    begin
        Initialize();
        if not TryOpenLiteral(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89930p89930VarA xor true'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenLiteral(var P: TestPage "PGC XorShape Literal")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: xor inside and.
    procedure XorShape_Nested_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Nested";
    begin
        Initialize();
        if not TryOpenNested(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''( p89931p89931VarA xor p89931p89931VarB ) and p89931p89931VarA'' at index ''19''. The error is: Expected the following character: ).');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenNested(var P: TestPage "PGC XorShape Nested")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: the operands the other way round.
    procedure XorShape_Reversed_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Reversed";
    begin
        Initialize();
        if not TryOpenReversed(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89932p89932VarB xor p89932p89932VarA'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenReversed(var P: TestPage "PGC XorShape Reversed")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: both operands true at open.
    procedure XorShape_BothTrue_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape BothTrue";
    begin
        Initialize();
        if not TryOpenBothTrue(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89933p89933VarA xor p89933p89933VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenBothTrue(var P: TestPage "PGC XorShape BothTrue")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: no OnOpenPage.
    procedure XorShape_NoOpen_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape NoOpen";
    begin
        Initialize();
        if not TryOpenNoOpen(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89934p89934VarA xor p89934p89934VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenNoOpen(var P: TestPage "PGC XorShape NoOpen")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: a second expression on the control.
    procedure XorShape_Second_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape Second";
    begin
        Initialize();
        if not TryOpenSecond(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89935p89935VarA xor p89935p89935VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpenSecond(var P: TestPage "PGC XorShape Second")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression: an action's Enabled.
    procedure XorShape_ActionEnabled_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorShape ActionEnabled";
    begin
        Initialize();
        if not TryOpenActionEnabled(P) then
            Observer.ObserveError('open')
        else begin
            if not TryReadActionEnabled(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89936p89936VarA xor p89936p89936VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadActionEnabled(var P: TestPage "PGC XorShape ActionEnabled")
    begin
        Observer.Observe('enabled', Format(P.Both.Enabled()));
    end;

    [TryFunction]
    local procedure TryOpenActionEnabled(var P: TestPage "PGC XorShape ActionEnabled")
    begin
        P.OpenEdit();
    end;

    local procedure Initialize()
    var
        Row: Record "PGC XorShape Row";
    begin
        Clear(Observer);
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Insert();
    end;
}
