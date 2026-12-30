// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own table 71280, pages 71281 to 71288, test codeunit 71289
// Probe (al-runner issue 12096): whether the row count of the source table or the variable names change the answer to an
//   Editable written with `xor`.
// Result: opening raises Expression:Parse with 0, 2 and 5 rows on a Card and a List repeater, and with every name form
//   here (one character, long, underscore, quoted). The message quotes each variable as p<id>p<id><Name> (a quoted name
//   inside its quotes) and gives the position of `xor` in that text.
// Not measured: Visible, Enabled and HideValue; other page types. Open modes other than OpenEdit; the name forms on a
//   page with a source table.
// See also: ControlExpressionXor.al (codeunit 89785), the same expression per property; ControlExpressionXorShapes.al
//   (codeunit 89940), Editable on other page shapes and an action's Enabled.
// local object: the rows and the variable names of the pages are what is under test.
// BC versions: 27, 28, 29 (by the corpus CI matrix)

table 71280 "PGC XorCount Row"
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

page 71281 "PGC XorCount CardRows"
{
    PageType = Card;
    SourceTable = "PGC XorCount Row";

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

page 71282 "PGC XorCount ListRows"
{
    PageType = List;
    SourceTable = "PGC XorCount Row";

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

page 71283 "PGC XorCount Short"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = A xor B; }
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
                    B := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        A := true;
    end;

    var
        A: Boolean;
        B: Boolean;
        VarText: Text[30];
}

page 71284 "PGC XorCount Long"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = FirstOperandWithAVeryLongVariableName xor SecondOperandWithAVeryLongVariableName; }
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
                    SecondOperandWithAVeryLongVariableName := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        FirstOperandWithAVeryLongVariableName := true;
    end;

    var
        FirstOperandWithAVeryLongVariableName: Boolean;
        SecondOperandWithAVeryLongVariableName: Boolean;
        VarText: Text[30];
}

page 71285 "PGC XorCount ShortLong"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = Flag xor MuchLongerVariableName; }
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
                    MuchLongerVariableName := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := true;
    end;

    var
        Flag: Boolean;
        MuchLongerVariableName: Boolean;
        VarText: Text[30];
}

page 71286 "PGC XorCount LongShort"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = MuchLongerVariableName xor Flag; }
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
                    Flag := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        MuchLongerVariableName := true;
    end;

    var
        MuchLongerVariableName: Boolean;
        Flag: Boolean;
        VarText: Text[30];
}

page 71287 "PGC XorCount Underscore"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = Var_A xor Var_B; }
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
                    Var_B := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Var_A := true;
    end;

    var
        Var_A: Boolean;
        Var_B: Boolean;
        VarText: Text[30];
}

page 71288 "PGC XorCount Quoted"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Ctl; VarText) { ApplicationArea = All; Editable = "Var A" xor "Var B"; }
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
                    "Var B" := true;
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        "Var A" := true;
    end;

    var
        "Var A": Boolean;
        "Var B": Boolean;
        VarText: Text[30];
}

codeunit 71289 "PGC XorCount Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression on a Card over a table with no row.
    procedure XorCount_CardRows0_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount CardRows";
    begin
        Initialize(0);
        if not TryOpenCardRows0(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadCardRows0(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71281p71281VarA xor p71281p71281VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadCardRows0(var P: TestPage "PGC XorCount CardRows")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenCardRows0(var P: TestPage "PGC XorCount CardRows")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression on a Card over a table with two rows.
    procedure XorCount_CardRows2_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount CardRows";
    begin
        Initialize(2);
        if not TryOpenCardRows2(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadCardRows2(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71281p71281VarA xor p71281p71281VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadCardRows2(var P: TestPage "PGC XorCount CardRows")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenCardRows2(var P: TestPage "PGC XorCount CardRows")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression on a Card over a table with five rows.
    procedure XorCount_CardRows5_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount CardRows";
    begin
        Initialize(5);
        if not TryOpenCardRows5(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadCardRows5(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71281p71281VarA xor p71281p71281VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadCardRows5(var P: TestPage "PGC XorCount CardRows")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenCardRows5(var P: TestPage "PGC XorCount CardRows")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression on a List repeater over a table with no row.
    procedure XorCount_ListRows0_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount ListRows";
    begin
        Initialize(0);
        if not TryOpenListRows0(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadListRows0(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71282p71282VarA xor p71282p71282VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadListRows0(var P: TestPage "PGC XorCount ListRows")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenListRows0(var P: TestPage "PGC XorCount ListRows")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression on a List repeater over a table with two rows.
    procedure XorCount_ListRows2_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount ListRows";
    begin
        Initialize(2);
        if not TryOpenListRows2(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadListRows2(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71282p71282VarA xor p71282p71282VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadListRows2(var P: TestPage "PGC XorCount ListRows")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenListRows2(var P: TestPage "PGC XorCount ListRows")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression on a List repeater over a table with five rows.
    procedure XorCount_ListRows5_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount ListRows";
    begin
        Initialize(5);
        if not TryOpenListRows5(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadListRows5(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71282p71282VarA xor p71282p71282VarB'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadListRows5(var P: TestPage "PGC XorCount ListRows")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenListRows5(var P: TestPage "PGC XorCount ListRows")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression with one-character variable names.
    procedure XorCount_Short_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount Short";
    begin
        Initialize(0);
        if not TryOpenShort(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadShort(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71283p71283A xor p71283p71283B'' at index ''14''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadShort(var P: TestPage "PGC XorCount Short")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenShort(var P: TestPage "PGC XorCount Short")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression with two long variable names.
    procedure XorCount_Long_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount Long";
    begin
        Initialize(0);
        if not TryOpenLong(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadLong(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71284p71284FirstOperandWithAVeryLongVariableName xor p71284p71284SecondOperandWithAVeryLongVariableName'' at index ''50''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadLong(var P: TestPage "PGC XorCount Long")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenLong(var P: TestPage "PGC XorCount Long")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression with a short name before a long one.
    procedure XorCount_ShortLong_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount ShortLong";
    begin
        Initialize(0);
        if not TryOpenShortLong(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadShortLong(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71285p71285Flag xor p71285p71285MuchLongerVariableName'' at index ''17''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadShortLong(var P: TestPage "PGC XorCount ShortLong")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenShortLong(var P: TestPage "PGC XorCount ShortLong")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression with a long name before a short one.
    procedure XorCount_LongShort_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount LongShort";
    begin
        Initialize(0);
        if not TryOpenLongShort(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadLongShort(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71286p71286MuchLongerVariableName xor p71286p71286Flag'' at index ''35''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadLongShort(var P: TestPage "PGC XorCount LongShort")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenLongShort(var P: TestPage "PGC XorCount LongShort")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression with variable names with an underscore.
    procedure XorCount_Underscore_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount Underscore";
    begin
        Initialize(0);
        if not TryOpenUnderscore(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadUnderscore(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''p71287p71287Var_A xor p71287p71287Var_B'' at index ''18''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadUnderscore(var P: TestPage "PGC XorCount Underscore")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenUnderscore(var P: TestPage "PGC XorCount Underscore")
    begin
        P.OpenEdit();
    end;

    [Test]
    // CLAIM: opening raises Expression:Parse for an xor control expression with quoted variable names.
    procedure XorCount_Quoted_OpenEdit_RaisesExpressionParse()
    var
        P: TestPage "PGC XorCount Quoted";
    begin
        Initialize(0);
        if not TryOpenQuoted(P) then
            Observer.ObserveError('open')
        else begin
            Observer.Observe('open', 'opened');
            if not TryReadQuoted(P) then
                Observer.ObserveError('read');
            P.Close();
        end;
        Observer.Expect('open|text', 'Error compiling dynamic control expression: ''"p71288p71288Var A" xor "p71288p71288Var B"'' at index ''20''. The error is: End of expression expected..');
        Observer.Expect('open|code', 'Expression:Parse');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryReadQuoted(var P: TestPage "PGC XorCount Quoted")
    begin
        Observer.Observe('editable', Format(P.Ctl.Editable()));
    end;

    [TryFunction]
    local procedure TryOpenQuoted(var P: TestPage "PGC XorCount Quoted")
    begin
        P.OpenEdit();
    end;

    local procedure Initialize(Rows: Integer)
    var
        Row: Record "PGC XorCount Row";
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
