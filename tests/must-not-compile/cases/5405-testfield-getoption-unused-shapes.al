// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// @expect AL0192 | The return value must be used for the method 'Caption'
// @expect AL0192 | The return value must be used for the method 'Visible'
// @expect AL0192 | The return value must be used for the method 'OK'
// @expect AL0192 | The return value must be used for the method 'Edit'
// @expect AL0192 | The return value must be used for the method 'GetOption'
// TestField.GetOption as a plain statement does not compile whatever the receiver and the statement around it: a TestPage parameter,
// var parameter and global, a field of a part, under asserterror, in a then and an else branch, a case branch, a for, while and repeat
// body, and a ModalPageHandler parameter; Caption, Visible, OK and Edit without parentheses do not compile either. The value assigned,
// used as a condition or passed as an argument compiles. Found by corpus pull request 2179, whose first form did not compile.
// CI does not compile must-not-compile cases: the @expect lines come from a local compile with the AL compiler 30.0.43
// (the build the corpus CI installs), which gives these diagnostics and no other on the System symbols of BC 27.5, 28.5
// and 29.0; check-must-not-compile.py passes on the BC 29 symbols.
table 58310 "MNC 5405 Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
    }
    keys { key(PK; "No.") { } }
}
page 58311 "MNC 5405 Lines"
{
    PageType = ListPart;
    SourceTable = "MNC 5405 Row";
    layout { area(Content) { repeater(R) { field(KindCtl; Rec.Kind) { } } } }
}
page 58312 "MNC 5405 Card"
{
    PageType = Card;
    SourceTable = "MNC 5405 Row";
    layout
    {
        area(Content)
        {
            field(KindCtl; Rec.Kind) { }
            part(Lines; "MNC 5405 Lines") { }
        }
    }
    actions { area(Processing) { action(Act) { trigger OnAction() begin end; } } }
}
codeunit 58313 "MNC 5405 GetOption Shapes"
{
    var
        G: TestPage "MNC 5405 Card";

    procedure Param(P: TestPage "MNC 5405 Card")
    begin
        P.KindCtl.GetOption(1);
    end;

    procedure VarParam(var P: TestPage "MNC 5405 Card")
    begin
        P.KindCtl.GetOption(1);
    end;

    procedure Global()
    begin
        G.KindCtl.GetOption(1);
    end;

    procedure PartField()
    var
        P: TestPage "MNC 5405 Card";
    begin
        P.Lines.KindCtl.GetOption(1);
    end;

    procedure UnderAsserterror()
    var
        P: TestPage "MNC 5405 Card";
    begin
        asserterror P.KindCtl.GetOption(1);
    end;

    procedure ThenElse(B: Boolean)
    var
        P: TestPage "MNC 5405 Card";
    begin
        if B then
            P.KindCtl.GetOption(1)
        else
            P.KindCtl.GetOption(2);
    end;

    procedure CaseBranch(I: Integer)
    var
        P: TestPage "MNC 5405 Card";
    begin
        case I of
            1:
                P.KindCtl.GetOption(1);
        end;
    end;

    procedure Loops()
    var
        P: TestPage "MNC 5405 Card";
        I: Integer;
    begin
        for I := 1 to 2 do
            P.KindCtl.GetOption(I);
        while false do
            P.KindCtl.GetOption(1);
        repeat
            P.KindCtl.GetOption(1);
        until true;
    end;

    procedure WithoutParentheses()
    var
        P: TestPage "MNC 5405 Card";
    begin
        P.KindCtl.Caption;
        P.KindCtl.Visible;
        P.OK;
        P.Edit;
    end;

    procedure Used()
    var
        P: TestPage "MNC 5405 Card";
        T: Text;
        V: Variant;
    begin
        T := P.KindCtl.GetOption(1);
        V := P.OK();
        if P.KindCtl.Visible() then;
        Message(P.KindCtl.GetOption(1));
    end;
}
codeunit 58314 "MNC 5405 GetOption Handler"
{
    Subtype = Test;

    [ModalPageHandler]
    procedure Handler(var P: TestPage "MNC 5405 Card")
    begin
        P.KindCtl.GetOption(1);
    end;
}
