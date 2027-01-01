// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-hidevalue-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 67483, pages 67526, 67527, 67528, 67529, 67563, test codeunit 67484
// Probe (al-runner issue 12409): whether reading a HideValue written with `xor` raises with no action or one action, and with
//   other row counts, another current row and other ways to the page mode. Two or more actions are not measured.
// See also: ControlExpressionXor.al (codeunit 89785), the same read on a card with no source table and no action.
// local object: the shape of the page is what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

table 67483 "PGC XorHide Row"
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

page 67526 "PGC XorHide Base"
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

page 67527 "PGC XorHide NoAction"
{
    PageType = Card;
    SourceTable = "PGC XorHide Row";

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

page 67528 "PGC XorHide ListNoAction"
{
    PageType = List;
    SourceTable = "PGC XorHide Row";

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

    trigger OnOpenPage()
    begin
        VarA := true;
    end;

    var
        VarA: Boolean;
        VarB: Boolean;
        VarText: Text[30];
}

page 67529 "PGC XorHide Card"
{
    PageType = Card;
    SourceTable = "PGC XorHide Row";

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

page 67563 "PGC XorHide List"
{
    PageType = List;
    SourceTable = "PGC XorHide Row";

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

codeunit 67484 "PGC XorHide Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    // CLAIM: on a card with no source table and one action, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_BaseWithAction_Read_Raises()
    var
        P: TestPage "PGC XorHide Base";
    begin
        Initialize(0);
        P.OpenEdit();
        if not TryRead0(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67526p67526VarA xor p67526p67526VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead0(var P: TestPage "PGC XorHide Base")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on a card over a table with no action, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_CardNoAction_Read_Raises()
    var
        P: TestPage "PGC XorHide NoAction";
    begin
        Initialize(1);
        P.OpenEdit();
        if not TryRead1(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67527p67527VarA xor p67527p67527VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead1(var P: TestPage "PGC XorHide NoAction")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on a list with no action, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_ListNoAction_Read_Raises()
    var
        P: TestPage "PGC XorHide ListNoAction";
    begin
        Initialize(1);
        P.OpenEdit();
        if not TryRead2(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67528p67528VarA xor p67528p67528VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead2(var P: TestPage "PGC XorHide ListNoAction")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on a card with no row, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_CardNoRow_Read_Raises()
    var
        P: TestPage "PGC XorHide Card";
    begin
        Initialize(0);
        P.OpenEdit();
        if not TryRead3(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67529p67529VarA xor p67529p67529VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead3(var P: TestPage "PGC XorHide Card")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on a card over two rows, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_CardTwoRows_Read_Raises()
    var
        P: TestPage "PGC XorHide Card";
    begin
        Initialize(2);
        P.OpenEdit();
        if not TryRead4(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67529p67529VarA xor p67529p67529VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead4(var P: TestPage "PGC XorHide Card")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on the second row of a card, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_CardSecondRow_Read_Raises()
    var
        P: TestPage "PGC XorHide Card";
    begin
        Initialize(2);
        P.OpenEdit();
        Observer.Observe('next', Format(P.Next()));
        if not TryRead5(P) then
            Observer.ObserveError('read');
        Observer.Expect('next', 'Yes');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67529p67529VarA xor p67529p67529VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead5(var P: TestPage "PGC XorHide Card")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on a list with no row, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_ListNoRow_Read_Raises()
    var
        P: TestPage "PGC XorHide List";
    begin
        Initialize(0);
        P.OpenEdit();
        if not TryRead6(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67563p67563VarA xor p67563p67563VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead6(var P: TestPage "PGC XorHide List")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on a list over two rows, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_ListTwoRows_Read_Raises()
    var
        P: TestPage "PGC XorHide List";
    begin
        Initialize(2);
        P.OpenEdit();
        if not TryRead7(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67563p67563VarA xor p67563p67563VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead7(var P: TestPage "PGC XorHide List")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on the second row of a list, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_ListSecondRow_Read_Raises()
    var
        P: TestPage "PGC XorHide List";
    begin
        Initialize(2);
        P.OpenEdit();
        Observer.Observe('next', Format(P.Next()));
        if not TryRead8(P) then
            Observer.ObserveError('read');
        Observer.Expect('next', 'Yes');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67563p67563VarA xor p67563p67563VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead8(var P: TestPage "PGC XorHide List")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: on a card opened with OpenView, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_CardView_Read_Raises()
    var
        P: TestPage "PGC XorHide Card";
    begin
        Initialize(1);
        P.OpenView();
        if not TryRead9(P) then
            Observer.ObserveError('read');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67529p67529VarA xor p67529p67529VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead9(var P: TestPage "PGC XorHide Card")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: after OpenView and the Edit action, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_CardViewThenEdit_Read_Raises()
    var
        P: TestPage "PGC XorHide Card";
    begin
        Initialize(1);
        P.OpenView();
        P.Edit().Invoke();
        Observer.Observe('edit', Format(P.Editable()));
        if not TryRead10(P) then
            Observer.ObserveError('read');
        Observer.Expect('edit', 'Yes');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67529p67529VarA xor p67529p67529VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead10(var P: TestPage "PGC XorHide Card")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    [Test]
    // CLAIM: after OpenEdit, the View action and the Edit action, reading a HideValue written with xor raises Expression:Parse.
    procedure XorHide_CardEditViewEdit_Read_Raises()
    var
        P: TestPage "PGC XorHide Card";
    begin
        Initialize(1);
        P.OpenEdit();
        P.View().Invoke();
        Observer.Observe('view', Format(P.Editable()));
        P.Edit().Invoke();
        Observer.Observe('edit', Format(P.Editable()));
        if not TryRead11(P) then
            Observer.ObserveError('read');
        Observer.Expect('view', 'No');
        Observer.Expect('edit', 'Yes');
        Observer.Expect('read|text', 'Error compiling dynamic control expression: ''p67529p67529VarA xor p67529p67529VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('read|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead11(var P: TestPage "PGC XorHide Card")
    begin
        Observer.Observe('read', Format(P.Ctl.HideValue()));
    end;

    local procedure Initialize(Rows: Integer)
    var
        Row: Record "PGC XorHide Row";
        i: Integer;
    begin
        Clear(Observer);
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row."No." := Format(i);
            Row.Insert();
        end;
    end;
}
