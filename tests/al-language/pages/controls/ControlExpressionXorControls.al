// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 67348 and 67349, 26 pages from 67365 to 67479, and pages 89780 and
//   89782 of ControlExpressionXor.al, test codeunit 67364
// Probe (al-runner issue 12409): whether a Visible, Enabled or HideValue written with `xor` raises on other page shapes,
//   on an action's or a group's property, over a temporary table and in a part.
// Result: opening raises Expression:Parse for an Enabled or Editable on every shape here, and for a Visible before BC 29;
//   reading a HideValue raises it. From BC 29 a Visible opens and reads Yes, except on OpenNew of a card with no source
//   table, which fails with DB:ClientInsertDenied.
// See also: ControlExpressionXor.al (codeunit 89785), the first card shape; ControlExpressionXorShapes.al (codeunit
//   89940), Editable on the other shapes.
// local object: the shape of the page is what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

table 67348 "PGC XorCtl Row"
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

table 67349 "PGC XorCtl Temp"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 67365 "PGC XorCtl Source Visible"
{
    PageType = Card;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Visible = VarA xor VarB; }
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

page 67366 "PGC XorCtl Repeater Visible"
{
    PageType = List;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Ctl; VarText) { ApplicationArea = All; Visible = VarA xor VarB; }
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

page 67367 "PGC XorCtl Group Visible"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(Ctl; VarText) { ApplicationArea = All; Visible = VarA xor VarB; }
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

page 67368 "PGC XorCtl Document Visible"
{
    PageType = Document;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Visible = VarA xor VarB; }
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

page 67369 "PGC XorCtl NoAct Visible"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Visible = VarA xor VarB; }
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

page 67398 "PGC XorCtl Source Enabled"
{
    PageType = Card;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Enabled = VarA xor VarB; }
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

page 67399 "PGC XorCtl Repeater Enabled"
{
    PageType = List;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Ctl; VarText) { ApplicationArea = All; Enabled = VarA xor VarB; }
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

page 67413 "PGC XorCtl Group Enabled"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(Ctl; VarText) { ApplicationArea = All; Enabled = VarA xor VarB; }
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

page 67416 "PGC XorCtl Document Enabled"
{
    PageType = Document;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Enabled = VarA xor VarB; }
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

page 67417 "PGC XorCtl NoAct Enabled"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Enabled = VarA xor VarB; }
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

page 67418 "PGC XorCtl Temp Visible"
{
    PageType = Card;
    SourceTable = "PGC XorCtl Temp";

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Visible = VarA xor VarB; }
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

page 67419 "PGC XorCtl Temp Enabled"
{
    PageType = Card;
    SourceTable = "PGC XorCtl Temp";

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Enabled = VarA xor VarB; }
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

page 67424 "PGC XorCtl Temp Editable"
{
    PageType = Card;
    SourceTable = "PGC XorCtl Temp";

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

page 67466 "PGC XorCtl TempList Editable"
{
    PageType = List;
    SourceTable = "PGC XorCtl Temp";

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

page 67467 "PGC XorCtl Action Visible"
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
                Visible = VarA xor VarB;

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

page 67468 "PGC XorCtl GrpProp Visible"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                Visible = VarA xor VarB;

                field(Ctl; VarText) { ApplicationArea = All; }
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

page 67469 "PGC XorCtl GrpProp Enabled"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                Enabled = VarA xor VarB;

                field(Ctl; VarText) { ApplicationArea = All; }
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

page 67471 "PGC XorCtl GrpProp Editable"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                Editable = VarA xor VarB;

                field(Ctl; VarText) { ApplicationArea = All; }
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

page 67472 "PGC XorCtl Source Hide"
{
    PageType = Card;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; HideValue = VarA xor VarB; }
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

page 67473 "PGC XorCtl Repeater Hide"
{
    PageType = List;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Ctl; VarText) { ApplicationArea = All; HideValue = VarA xor VarB; }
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

page 67474 "PGC XorCtl Part Visible"
{
    PageType = ListPart;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Ctl; VarText) { ApplicationArea = All; Visible = VarA xor VarB; }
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

page 67475 "PGC XorCtl Host Visible"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "PGC XorCtl Part Visible") { ApplicationArea = All; }
        }
    }
}

page 67476 "PGC XorCtl Part Enabled"
{
    PageType = ListPart;
    SourceTable = "PGC XorCtl Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Ctl; VarText) { ApplicationArea = All; Enabled = VarA xor VarB; }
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

page 67477 "PGC XorCtl Host Enabled"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "PGC XorCtl Part Enabled") { ApplicationArea = All; }
        }
    }
}

page 67478 "PGC XorCtl Part Editable"
{
    PageType = ListPart;
    SourceTable = "PGC XorCtl Row";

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

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 67479 "PGC XorCtl Host Editable"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "PGC XorCtl Part Editable") { ApplicationArea = All; }
        }
    }
}

codeunit 67364 "PGC XorCtl Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    // CLAIM: A card with a source table: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_SourceVisible_Open()
    var
        P: TestPage "PGC XorCtl Source Visible";
    begin
        Initialize();
        if not TryOpen0(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead0(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67365p67365VarA xor p67365p67365VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen0(var P: TestPage "PGC XorCtl Source Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead0(var P: TestPage "PGC XorCtl Source Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A List repeater field: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_RepeaterVisible_Open()
    var
        P: TestPage "PGC XorCtl Repeater Visible";
    begin
        Initialize();
        if not TryOpen1(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead1(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67366p67366VarA xor p67366p67366VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen1(var P: TestPage "PGC XorCtl Repeater Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead1(var P: TestPage "PGC XorCtl Repeater Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A field in a group: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_GroupVisible_Open()
    var
        P: TestPage "PGC XorCtl Group Visible";
    begin
        Initialize();
        if not TryOpen2(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead2(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67367p67367VarA xor p67367p67367VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen2(var P: TestPage "PGC XorCtl Group Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead2(var P: TestPage "PGC XorCtl Group Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A Document: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_DocumentVisible_Open()
    var
        P: TestPage "PGC XorCtl Document Visible";
    begin
        Initialize();
        if not TryOpen3(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead3(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67368p67368VarA xor p67368p67368VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen3(var P: TestPage "PGC XorCtl Document Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead3(var P: TestPage "PGC XorCtl Document Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A card with no action: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_NoActVisible_Open()
    var
        P: TestPage "PGC XorCtl NoAct Visible";
    begin
        Initialize();
        if not TryOpen4(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead4(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67369p67369VarA xor p67369p67369VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen4(var P: TestPage "PGC XorCtl NoAct Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead4(var P: TestPage "PGC XorCtl NoAct Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A card opened with OpenView: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_OpenViewVisible_Open()
    var
        P: TestPage "PGC XorExpr Visible";
    begin
        Initialize();
        if not TryOpen5(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead5(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89780p89780VarA xor p89780p89780VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen5(var P: TestPage "PGC XorExpr Visible")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryRead5(var P: TestPage "PGC XorExpr Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: on OpenNew of a card with no source table a Visible written with xor fails the open before BC 29; from BC 29
    // the page compiles and the open fails on the insert it may not do.
    procedure XorCtl_OpenNewVisible_Open()
    var
        P: TestPage "PGC XorExpr Visible";
    begin
        Initialize();
        if not TryOpen6(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead6(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open|text', 'Sorry, the current permissions prevented the action. (Page 89780 PGC XorExpr Visible Insert: AL Language Coverage Tests)');
        Observer.Expect('open|code', 'DB:ClientInsertDenied');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89780p89780VarA xor p89780p89780VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen6(var P: TestPage "PGC XorExpr Visible")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryRead6(var P: TestPage "PGC XorExpr Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A card with a source table: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_SourceEnabled_Open()
    var
        P: TestPage "PGC XorCtl Source Enabled";
    begin
        Initialize();
        if not TryOpen7(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead7(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67398p67398VarA xor p67398p67398VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen7(var P: TestPage "PGC XorCtl Source Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead7(var P: TestPage "PGC XorCtl Source Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A List repeater field: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_RepeaterEnabled_Open()
    var
        P: TestPage "PGC XorCtl Repeater Enabled";
    begin
        Initialize();
        if not TryOpen8(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead8(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67399p67399VarA xor p67399p67399VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen8(var P: TestPage "PGC XorCtl Repeater Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead8(var P: TestPage "PGC XorCtl Repeater Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A field in a group: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_GroupEnabled_Open()
    var
        P: TestPage "PGC XorCtl Group Enabled";
    begin
        Initialize();
        if not TryOpen9(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead9(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67413p67413VarA xor p67413p67413VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen9(var P: TestPage "PGC XorCtl Group Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead9(var P: TestPage "PGC XorCtl Group Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A Document: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_DocumentEnabled_Open()
    var
        P: TestPage "PGC XorCtl Document Enabled";
    begin
        Initialize();
        if not TryOpen10(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead10(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67416p67416VarA xor p67416p67416VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen10(var P: TestPage "PGC XorCtl Document Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead10(var P: TestPage "PGC XorCtl Document Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A card with no action: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_NoActEnabled_Open()
    var
        P: TestPage "PGC XorCtl NoAct Enabled";
    begin
        Initialize();
        if not TryOpen11(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead11(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67417p67417VarA xor p67417p67417VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen11(var P: TestPage "PGC XorCtl NoAct Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead11(var P: TestPage "PGC XorCtl NoAct Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A card opened with OpenView: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_OpenViewEnabled_Open()
    var
        P: TestPage "PGC XorExpr Enabled";
    begin
        Initialize();
        if not TryOpen12(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead12(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89782p89782VarA xor p89782p89782VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen12(var P: TestPage "PGC XorExpr Enabled")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryRead12(var P: TestPage "PGC XorExpr Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A card opened with OpenNew: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_OpenNewEnabled_Open()
    var
        P: TestPage "PGC XorExpr Enabled";
    begin
        Initialize();
        if not TryOpen13(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead13(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p89782p89782VarA xor p89782p89782VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen13(var P: TestPage "PGC XorExpr Enabled")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryRead13(var P: TestPage "PGC XorExpr Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A card over a temporary table: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_TemporaryVisible_Open()
    var
        P: TestPage "PGC XorCtl Temp Visible";
    begin
        Initialize();
        if not TryOpen14(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead14(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67418p67418VarA xor p67418p67418VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen14(var P: TestPage "PGC XorCtl Temp Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead14(var P: TestPage "PGC XorCtl Temp Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A card over a temporary table: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_TemporaryEnabled_Open()
    var
        P: TestPage "PGC XorCtl Temp Enabled";
    begin
        Initialize();
        if not TryOpen15(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead15(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67419p67419VarA xor p67419p67419VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen15(var P: TestPage "PGC XorCtl Temp Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead15(var P: TestPage "PGC XorCtl Temp Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A card over a temporary table: an Editable written with xor fails the open with Expression:Parse.
    procedure XorCtl_TemporaryEditable_Open()
    var
        P: TestPage "PGC XorCtl Temp Editable";
    begin
        Initialize();
        if not TryOpen16(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead16(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67424p67424VarA xor p67424p67424VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen16(var P: TestPage "PGC XorCtl Temp Editable")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead16(var P: TestPage "PGC XorCtl Temp Editable")
    begin
        Observer.Observe('open', Format(P.Ctl.Editable()));
    end;

    [Test]
    // CLAIM: A List over a temporary table: an Editable written with xor fails the open with Expression:Parse.
    procedure XorCtl_TemporaryListEditable_Open()
    var
        P: TestPage "PGC XorCtl TempList Editable";
    begin
        Initialize();
        if not TryOpen17(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead17(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67466p67466VarA xor p67466p67466VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen17(var P: TestPage "PGC XorCtl TempList Editable")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead17(var P: TestPage "PGC XorCtl TempList Editable")
    begin
        Observer.Observe('open', Format(P.Ctl.Editable()));
    end;

    [Test]
    // CLAIM: An action: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_ActionVisible_Open()
    var
        P: TestPage "PGC XorCtl Action Visible";
    begin
        Initialize();
        if not TryOpen18(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead18(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67467p67467VarA xor p67467p67467VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen18(var P: TestPage "PGC XorCtl Action Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead18(var P: TestPage "PGC XorCtl Action Visible")
    begin
        Observer.Observe('open', Format(P.Both.Visible()));
    end;

    [Test]
    // CLAIM: The group around a field, read on the field: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_GroupOwnVisible_Open()
    var
        P: TestPage "PGC XorCtl GrpProp Visible";
    begin
        Initialize();
        if not TryOpen19(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead19(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67468p67468VarA xor p67468p67468VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen19(var P: TestPage "PGC XorCtl GrpProp Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead19(var P: TestPage "PGC XorCtl GrpProp Visible")
    begin
        Observer.Observe('open', Format(P.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: The group around a field, read on the field: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_GroupOwnEnabled_Open()
    var
        P: TestPage "PGC XorCtl GrpProp Enabled";
    begin
        Initialize();
        if not TryOpen20(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead20(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67469p67469VarA xor p67469p67469VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen20(var P: TestPage "PGC XorCtl GrpProp Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead20(var P: TestPage "PGC XorCtl GrpProp Enabled")
    begin
        Observer.Observe('open', Format(P.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: The group around a field, read on the field: an Editable written with xor fails the open with Expression:Parse.
    procedure XorCtl_GroupOwnEditable_Open()
    var
        P: TestPage "PGC XorCtl GrpProp Editable";
    begin
        Initialize();
        if not TryOpen21(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead21(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67471p67471VarA xor p67471p67471VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen21(var P: TestPage "PGC XorCtl GrpProp Editable")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead21(var P: TestPage "PGC XorCtl GrpProp Editable")
    begin
        Observer.Observe('open', Format(P.Ctl.Editable()));
    end;

    [Test]
    // CLAIM: A card with a source table: a HideValue written with xor lets the page open and raises when read.
    procedure XorCtl_SourceHideValue_Read()
    var
        P: TestPage "PGC XorCtl Source Hide";
    begin
        Initialize();
        if not TryOpen22(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead22(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67472p67472VarA xor p67472p67472VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen22(var P: TestPage "PGC XorCtl Source Hide")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead22(var P: TestPage "PGC XorCtl Source Hide")
    begin
        Observer.Observe('open', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: A List repeater field: a HideValue written with xor lets the page open and raises when read.
    procedure XorCtl_RepeaterHideValue_Read()
    var
        P: TestPage "PGC XorCtl Repeater Hide";
    begin
        Initialize();
        if not TryOpen23(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead23(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67473p67473VarA xor p67473p67473VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen23(var P: TestPage "PGC XorCtl Repeater Hide")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead23(var P: TestPage "PGC XorCtl Repeater Hide")
    begin
        Observer.Observe('open', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: A field of a ListPart, read through the host card: a Visible written with xor fails the open before BC 29 and reads Yes from BC 29.
    procedure XorCtl_PartVisible_Open()
    var
        P: TestPage "PGC XorCtl Host Visible";
    begin
        Initialize();
        if not TryOpen24(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead24(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
#if BC29PLUS // BC 29 compiles a Visible written with xor
        Observer.Expect('open', 'Yes');
#else
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67474p67474VarA xor p67474p67474VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen24(var P: TestPage "PGC XorCtl Host Visible")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead24(var P: TestPage "PGC XorCtl Host Visible")
    begin
        Observer.Observe('open', Format(P.Lines.Ctl.Visible()));
    end;

    [Test]
    // CLAIM: A field of a ListPart, read through the host card: an Enabled written with xor fails the open with Expression:Parse.
    procedure XorCtl_PartEnabled_Open()
    var
        P: TestPage "PGC XorCtl Host Enabled";
    begin
        Initialize();
        if not TryOpen25(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead25(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67476p67476VarA xor p67476p67476VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen25(var P: TestPage "PGC XorCtl Host Enabled")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead25(var P: TestPage "PGC XorCtl Host Enabled")
    begin
        Observer.Observe('open', Format(P.Lines.Ctl.Enabled()));
    end;

    [Test]
    // CLAIM: A field of a ListPart, read through the host card: an Editable written with xor fails the open with Expression:Parse.
    procedure XorCtl_PartEditable_Open()
    var
        P: TestPage "PGC XorCtl Host Editable";
    begin
        Initialize();
        if not TryOpen26(P) then
            Observer.ObserveError('open')
        else begin
            if not TryRead26(P) then
                Observer.ObserveError('read')
            else
                P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p67478p67478VarA xor p67478p67478VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryOpen26(var P: TestPage "PGC XorCtl Host Editable")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure TryRead26(var P: TestPage "PGC XorCtl Host Editable")
    begin
        Observer.Observe('open', Format(P.Lines.Ctl.Editable()));
    end;

    local procedure Initialize()
    var
        Row: Record "PGC XorCtl Row";
    begin
        Clear(Observer);
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Insert();
    end;
}
