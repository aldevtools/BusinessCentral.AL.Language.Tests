// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-visible-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own pages 89770 to 89774, test codeunit 89775
// Probe, observe round: what opening a page does where a control property is an expression with `xor`.
// local object: the control properties of the pages are what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

page 89770 "PGC XorExpr Visible"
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

page 89771 "PGC XorExpr Editable"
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

page 89772 "PGC XorExpr Enabled"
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

page 89773 "PGC XorExpr Hide"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; HideValue = VarA xor VarB; }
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

page 89774 "PGC XorExpr Or"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Visible = VarA or VarB; }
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

codeunit 89775 "PGC XorExpr Tests"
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
        else
            Observer.Observe('open', 'opened');
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenVisible(var P: TestPage "PGC XorExpr Visible")
    begin
        P.OpenView();
        P.Close();
    end;

    [Test]
    procedure XorExpr_Editable_Open()
    var
        P: TestPage "PGC XorExpr Editable";
    begin
        Initialize();
        if not TryOpenEditable(P) then
            Observer.ObserveError('open')
        else
            Observer.Observe('open', 'opened');
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenEditable(var P: TestPage "PGC XorExpr Editable")
    begin
        P.OpenView();
        P.Close();
    end;

    [Test]
    procedure XorExpr_Enabled_Open()
    var
        P: TestPage "PGC XorExpr Enabled";
    begin
        Initialize();
        if not TryOpenEnabled(P) then
            Observer.ObserveError('open')
        else
            Observer.Observe('open', 'opened');
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenEnabled(var P: TestPage "PGC XorExpr Enabled")
    begin
        P.OpenView();
        P.Close();
    end;

    [Test]
    procedure XorExpr_Hide_Open()
    var
        P: TestPage "PGC XorExpr Hide";
    begin
        Initialize();
        if not TryOpenHide(P) then
            Observer.ObserveError('open')
        else
            Observer.Observe('open', 'opened');
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenHide(var P: TestPage "PGC XorExpr Hide")
    begin
        P.OpenView();
        P.Close();
    end;

    [Test]
    procedure XorExpr_Or_Open()
    var
        P: TestPage "PGC XorExpr Or";
    begin
        Initialize();
        if not TryOpenOr(P) then
            Observer.ObserveError('open')
        else
            Observer.Observe('open', 'opened');
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryOpenOr(var P: TestPage "PGC XorExpr Or")
    begin
        P.OpenView();
        P.Close();
    end;

    local procedure Initialize()
    begin
        Clear(Observer);
    end;
}
