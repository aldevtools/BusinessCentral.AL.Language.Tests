// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-visible-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own pages 89780 to 89784, test codeunit 89785
// Probe, observe round: what opening a page does, and what the property reads, where a control property is an expression with `xor`.
// local object: the control properties of the pages are what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

page 89780 "PGC XorExpr Visible"
{
    PageType = Card;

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

page 89781 "PGC XorExpr Editable"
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

page 89782 "PGC XorExpr Enabled"
{
    PageType = Card;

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

page 89783 "PGC XorExpr Hide"
{
    PageType = Card;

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

page 89784 "PGC XorExpr Or"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Visible = VarA or VarB; }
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

codeunit 89785 "PGC XorExpr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure XorExpr_Visible_Open()
    var
        P: TestPage "PGC XorExpr Visible";
    begin
        Initialize();
        if not TryOpenVisible(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Visible()));
            P.Both.Invoke();
            Observer.Observe('both', Format(P.Ctl.Visible()));
            P.Close();
        end;
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenVisible(var P: TestPage "PGC XorExpr Visible")
    begin
        P.OpenEdit();
    end;

    [Test]
    procedure XorExpr_Editable_Open()
    var
        P: TestPage "PGC XorExpr Editable";
    begin
        Initialize();
        if not TryOpenEditable(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Editable()));
            P.Both.Invoke();
            Observer.Observe('both', Format(P.Ctl.Editable()));
            P.Close();
        end;
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenEditable(var P: TestPage "PGC XorExpr Editable")
    begin
        P.OpenEdit();
    end;

    [Test]
    procedure XorExpr_Enabled_Open()
    var
        P: TestPage "PGC XorExpr Enabled";
    begin
        Initialize();
        if not TryOpenEnabled(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Enabled()));
            P.Both.Invoke();
            Observer.Observe('both', Format(P.Ctl.Enabled()));
            P.Close();
        end;
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenEnabled(var P: TestPage "PGC XorExpr Enabled")
    begin
        P.OpenEdit();
    end;

    [Test]
    procedure XorExpr_Hide_Open()
    var
        P: TestPage "PGC XorExpr Hide";
    begin
        Initialize();
        if not TryOpenHide(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.HideValue()));
            P.Both.Invoke();
            Observer.Observe('both', Format(P.Ctl.HideValue()));
            P.Close();
        end;
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenHide(var P: TestPage "PGC XorExpr Hide")
    begin
        P.OpenEdit();
    end;

    [Test]
    procedure XorExpr_Or_Open()
    var
        P: TestPage "PGC XorExpr Or";
    begin
        Initialize();
        if not TryOpenOr(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', Format(P.Ctl.Visible()));
            P.Both.Invoke();
            Observer.Observe('both', Format(P.Ctl.Visible()));
            P.Close();
        end;
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenOr(var P: TestPage "PGC XorExpr Or")
    begin
        P.OpenEdit();
    end;

    local procedure Initialize()
    begin
        Clear(Observer);
    end;
}
