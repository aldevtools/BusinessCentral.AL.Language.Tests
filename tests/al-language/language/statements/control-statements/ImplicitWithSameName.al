// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-deprecating-with-statements-overview
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none of the shared tables (procedures of the table and of the caller with the same name are under test)
// BC versions: 27.5+
//
// Area: the implicit `with Rec do` around the code of a page, a page extension, the OnRun trigger of a codeunit with
// TableNo, and the triggers and columns of a report data item. A bare name that both the record and the calling object have, by access
// of the table's procedure, by form of the call and by place of the code. Switched off: ImplicitWithSwitchedOff.al.

// local object: the access of its own procedures is under test
table 94677 "LT ImplWith Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Result; Text[100]) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }

    trigger OnDelete()
    begin
        Error('deleted without its trigger');
    end;

    procedure Both(): Text
    begin
        exit('table');
    end;

    procedure BothWithParameter(Value: Integer): Text
    begin
        exit('table' + Format(Value));
    end;

    procedure BothNumber(): Integer
    begin
        exit(1);
    end;

    internal procedure BothInternal(): Text
    begin
        exit('table');
    end;

    protected procedure BothProtected(): Text
    begin
        exit('table');
    end;

    local procedure BothLocal(): Text
    begin
        exit('table');
    end;

    procedure Overloaded(Value: Integer): Text
    begin
        exit('table integer');
    end;

    procedure Overloaded(Value: Text): Text
    begin
        exit('table text');
    end;

    procedure HalfHidden(Value: Integer): Text
    begin
        exit('table');
    end;

    local procedure HalfHidden(Value: Text): Text
    begin
        exit('table local');
    end;

    procedure OfBasePage(): Text
    begin
        exit('table');
    end;

    [TryFunction]
    procedure TryBoth()
    begin
    end;

    procedure NoteCaller()
    begin
        Result := 'table';
    end;

    procedure Random(Value: Integer): Integer
    begin
        exit(1000);
    end;

    procedure Update(SaveRecord: Boolean)
    begin
        Result := 'table';
    end;

    procedure Activate(Refresh: Boolean)
    begin
        Result := 'table';
    end;
}

// local object: the access of its own procedures is under test
tableextension 94672 "LT ImplWith Row Ext" extends "LT ImplWith Row"
{
    procedure BothInExtension(): Text
    begin
        exit('table');
    end;
}

// local object: a codeunit with TableNo is the caller under test
codeunit 94672 "LT ImplWith Code"
{
    TableNo = "LT ImplWith Row";

    trigger OnRun()
    var
        Form: Text;
    begin
        Form := Rec.Result;
        Found := '';
        case Form of
            'call':
                Rec.Result := Both();
            'no parentheses':
                Rec.Result := Both;
            'parameter':
                Rec.Result := BothWithParameter(5);
            'argument':
                Rec.Result := BothWithParameter(BothNumber());
            'statement':
                begin
                    NoteCaller();
                    SetFound(Rec);
                end;
            'statement only':
                begin
                    NoteCaller;
                    SetFound(Rec);
                end;
            'extension':
                Rec.Result := BothInExtension();
            'internal':
                Rec.Result := BothInternal();
            'protected':
                Rec.Result := BothProtected();
            'protected only':
                Rec.Result := BothProtected;
            'local':
                Rec.Result := BothLocal();
            'local only':
                Rec.Result := BothLocal;
            'overloads':
                Rec.Result := Overloaded('x');
            'visible overload':
                Rec.Result := HalfHidden(5);
            'try condition':
                if TryBoth() then
                    Rec.Result := 'table succeeds'
                else
                    Rec.Result := 'own fails';
            'try assigned':
                begin
                    Succeeded := TryBoth();
                    Rec.Result := Format(Succeeded, 0, 9);
                end;
            'built-in':
                Rec.Result := Format(Count());
            'built-in only':
                Rec.Result := Format(Count);
            'system function':
                Rec.Result := Format(Random(1));
            'built-in statement':
                begin
                    DeleteAll();
                    SetFound(Rec);
                end;
            'this':
                Rec.Result := this.Both();
            'in procedure':
                Rec.Result := InProcedure();
        end;
    end;

    local procedure SetFound(var Row: Record "LT ImplWith Row")
    begin
        if Found <> '' then
            Row.Result := Found;
        if Row.IsEmpty() then
            Row.Result := 'gone';
    end;

    local procedure InProcedure(): Text
    begin
        exit(Both());
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure BothWithParameter(Value: Integer): Text
    begin
        exit('own' + Format(Value));
    end;

    local procedure BothNumber(): Integer
    begin
        exit(2);
    end;

    local procedure BothInternal(): Text
    begin
        exit('own');
    end;

    local procedure BothProtected(): Text
    begin
        exit('own');
    end;

    local procedure BothLocal(): Text
    begin
        exit('own');
    end;

    local procedure BothInExtension(): Text
    begin
        exit('own');
    end;

    local procedure Overloaded(Value: Text): Text
    begin
        exit('own');
    end;

    local procedure HalfHidden(Value: Integer): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    [TryFunction]
    local procedure TryBoth()
    begin
        Error('own');
    end;

    local procedure NoteCaller()
    begin
        Found := 'own';
    end;

    local procedure DeleteAll()
    begin
        Found := 'own';
    end;

    var
        Found: Text;
        Succeeded: Boolean;
}

// local object: a page is the caller under test
page 94675 "LT ImplWith Page"
{
    PageType = Card;
    SourceTable = "LT ImplWith Row";

    layout
    {
        area(Content)
        {
            field(FromExpression; Both())
            {
                ApplicationArea = All;
            }
            field(FromTrigger; FoundInTrigger)
            {
                ApplicationArea = All;
            }
            field(FromValidate; Entered)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Entered := Both();
                end;
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(FromAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Entered := Both();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        FoundInTrigger := Both();
    end;

    procedure Calculate(Form: Text) Answer: Text
    begin
        case Form of
            'call':
                Answer := Both();
            'no parentheses':
                Answer := Both;
            'parameter':
                Answer := BothWithParameter(5);
            'argument':
                Answer := BothWithParameter(BothNumber());
            'statement':
                begin
                    NoteCaller();
                    Answer := TakeFound();
                end;
            'statement only':
                begin
                    NoteCaller;
                    Answer := TakeFound();
                end;
            'extension':
                Answer := BothInExtension();
            'internal':
                Answer := BothInternal();
            'protected':
                Answer := BothProtected();
            'protected only':
                Answer := BothProtected;
            'local':
                Answer := BothLocal();
            'local only':
                Answer := BothLocal;
            'overloads':
                Answer := Overloaded('x');
            'visible overload':
                Answer := HalfHidden(5);
            'try condition':
                if TryBoth() then
                    Answer := 'table succeeds'
                else
                    Answer := 'own fails';
            'try assigned':
                begin
                    Succeeded := TryBoth();
                    Answer := Format(Succeeded, 0, 9);
                end;
            'built-in':
                Answer := Format(Count());
            'built-in only':
                Answer := Format(Count);
            'system function':
                Answer := Format(Random(1));
            'built-in statement':
                begin
                    DeleteAll();
                    Answer := TakeFound();
                end;
            'page method':
                begin
                    Update(false);
                    Answer := TakeFound();
                end;
            'only page method':
                begin
                    Activate(false);
                    Answer := TakeFound();
                end;
        end;
    end;

    local procedure TakeFound(): Text
    begin
        if Rec.IsEmpty() then
            exit('gone');
        if Found <> '' then
            exit(Found);
        exit(Rec.Result);
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure BothWithParameter(Value: Integer): Text
    begin
        exit('own' + Format(Value));
    end;

    local procedure BothNumber(): Integer
    begin
        exit(2);
    end;

    local procedure BothInternal(): Text
    begin
        exit('own');
    end;

    local procedure BothProtected(): Text
    begin
        exit('own');
    end;

    local procedure BothLocal(): Text
    begin
        exit('own');
    end;

    local procedure BothInExtension(): Text
    begin
        exit('own');
    end;

    local procedure Overloaded(Value: Text): Text
    begin
        exit('own');
    end;

    local procedure HalfHidden(Value: Integer): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    [TryFunction]
    local procedure TryBoth()
    begin
        Error('own');
    end;

    local procedure NoteCaller()
    begin
        Found := 'own';
    end;

    local procedure DeleteAll()
    begin
        Found := 'own';
    end;

    local procedure Update(SaveRecord: Boolean)
    begin
        Found := 'own';
    end;

    var
        Found: Text;
        Succeeded: Boolean;
        FoundInTrigger: Text;
        Entered: Text;
}

// local object: the base of the page extension under test
page 94677 "LT ImplWith Base"
{
    PageType = Card;
    SourceTable = "LT ImplWith Row";

    procedure OfBasePage(): Text
    begin
        exit('base page');
    end;
}

// local object: a page extension is the caller under test
pageextension 94676 "LT ImplWith Page Ext" extends "LT ImplWith Base"
{
    procedure Calculate(Form: Text) Answer: Text
    begin
        case Form of
            'call':
                Answer := Both();
            'no parentheses':
                Answer := Both;
            'parameter':
                Answer := BothWithParameter(5);
            'argument':
                Answer := BothWithParameter(BothNumber());
            'statement':
                begin
                    NoteCaller();
                    Answer := TakeFound();
                end;
            'statement only':
                begin
                    NoteCaller;
                    Answer := TakeFound();
                end;
            'extension':
                Answer := BothInExtension();
            'internal':
                Answer := BothInternal();
            'protected':
                Answer := BothProtected();
            'protected only':
                Answer := BothProtected;
            'local':
                Answer := BothLocal();
            'local only':
                Answer := BothLocal;
            'overloads':
                Answer := Overloaded('x');
            'visible overload':
                Answer := HalfHidden(5);
            'try condition':
                if TryBoth() then
                    Answer := 'table succeeds'
                else
                    Answer := 'own fails';
            'try assigned':
                begin
                    Succeeded := TryBoth();
                    Answer := Format(Succeeded, 0, 9);
                end;
            'built-in':
                Answer := Format(Count());
            'built-in only':
                Answer := Format(Count);
            'system function':
                Answer := Format(Random(1));
            'built-in statement':
                begin
                    DeleteAll();
                    Answer := TakeFound();
                end;
            'page method':
                begin
                    Update(false);
                    Answer := TakeFound();
                end;
            'only page method':
                begin
                    Activate(false);
                    Answer := TakeFound();
                end;
            'base page':
                Answer := OfBasePage();
        end;
    end;

    local procedure TakeFound(): Text
    begin
        if Rec.IsEmpty() then
            exit('gone');
        if Found <> '' then
            exit(Found);
        exit(Rec.Result);
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure BothWithParameter(Value: Integer): Text
    begin
        exit('own' + Format(Value));
    end;

    local procedure BothNumber(): Integer
    begin
        exit(2);
    end;

    local procedure BothInternal(): Text
    begin
        exit('own');
    end;

    local procedure BothProtected(): Text
    begin
        exit('own');
    end;

    local procedure BothLocal(): Text
    begin
        exit('own');
    end;

    local procedure BothInExtension(): Text
    begin
        exit('own');
    end;

    local procedure Overloaded(Value: Text): Text
    begin
        exit('own');
    end;

    local procedure HalfHidden(Value: Integer): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    [TryFunction]
    local procedure TryBoth()
    begin
        Error('own');
    end;

    local procedure NoteCaller()
    begin
        Found := 'own';
    end;

    local procedure DeleteAll()
    begin
        Found := 'own';
    end;

    local procedure Update(SaveRecord: Boolean)
    begin
        Found := 'own';
    end;

    var
        Found: Text;
        Succeeded: Boolean;
}

// local object: the data item of a report is the caller under test
report 94677 "LT ImplWith Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "LT ImplWith Row")
        {
            trigger OnAfterGetRecord()
            begin
                case Form of
                    'call':
                        Answer := Both();
                    'no parentheses':
                        Answer := Both;
                    'parameter':
                        Answer := BothWithParameter(5);
                    'argument':
                        Answer := BothWithParameter(BothNumber());
                    'statement':
                        begin
                            NoteCaller();
                            Answer := TakeFound(Item);
                        end;
                    'statement only':
                        begin
                            NoteCaller;
                            Answer := TakeFound(Item);
                        end;
                    'extension':
                        Answer := BothInExtension();
                    'internal':
                        Answer := BothInternal();
                    'protected':
                        Answer := BothProtected();
                    'protected only':
                        Answer := BothProtected;
                    'local':
                        Answer := BothLocal();
                    'local only':
                        Answer := BothLocal;
                    'overloads':
                        Answer := Overloaded('x');
                    'visible overload':
                        Answer := HalfHidden(5);
                    'try condition':
                        if TryBoth() then
                            Answer := 'table succeeds'
                        else
                            Answer := 'own fails';
                    'try assigned':
                        begin
                            Succeeded := TryBoth();
                            Answer := Format(Succeeded, 0, 9);
                        end;
                    'built-in':
                        Answer := Format(Count());
                    'built-in only':
                        Answer := Format(Count);
                    'system function':
                        Answer := Format(Random(1));
                    'built-in statement':
                        begin
                            DeleteAll();
                            Answer := TakeFound(Item);
                        end;
                end;
                Error(Answer);
            end;
        }
    }

    procedure SetForm(NewForm: Text)
    begin
        Form := NewForm;
    end;

    local procedure TakeFound(var Row: Record "LT ImplWith Row"): Text
    begin
        if Row.IsEmpty() then
            exit('gone');
        if Found <> '' then
            exit(Found);
        exit(Row.Result);
    end;

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure BothWithParameter(Value: Integer): Text
    begin
        exit('own' + Format(Value));
    end;

    local procedure BothNumber(): Integer
    begin
        exit(2);
    end;

    local procedure BothInternal(): Text
    begin
        exit('own');
    end;

    local procedure BothProtected(): Text
    begin
        exit('own');
    end;

    local procedure BothLocal(): Text
    begin
        exit('own');
    end;

    local procedure BothInExtension(): Text
    begin
        exit('own');
    end;

    local procedure Overloaded(Value: Text): Text
    begin
        exit('own');
    end;

    local procedure HalfHidden(Value: Integer): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    [TryFunction]
    local procedure TryBoth()
    begin
        Error('own');
    end;

    local procedure NoteCaller()
    begin
        Found := 'own';
    end;

    local procedure DeleteAll()
    begin
        Found := 'own';
    end;

    var
        Form: Text;
        Answer: Text;
        Found: Text;
        Succeeded: Boolean;
}
// local object: the column source expressions of a report are the caller under test
report 94676 "LT ImplWith Columns"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "LT ImplWith Row")
        {
            column(Call; Both()) { }
            column(Parameter; BothWithParameter(5)) { }
            column(Extension; BothInExtension()) { }
            column(Internal; BothInternal()) { }
            column(Protected; BothProtected()) { }
            column(Local; BothLocal()) { }
            column(OneOverload; Overloaded('x')) { }
            column(BuiltIn; Count()) { }
            column(SystemFunction; Random(1)) { }
        }
    }

    local procedure Both(): Text
    begin
        exit('own');
    end;

    local procedure BothWithParameter(Value: Integer): Text
    begin
        exit('own' + Format(Value));
    end;

    local procedure BothNumber(): Integer
    begin
        exit(2);
    end;

    local procedure BothInternal(): Text
    begin
        exit('own');
    end;

    local procedure BothProtected(): Text
    begin
        exit('own');
    end;

    local procedure BothLocal(): Text
    begin
        exit('own');
    end;

    local procedure BothInExtension(): Text
    begin
        exit('own');
    end;

    local procedure Overloaded(Value: Text): Text
    begin
        exit('own');
    end;

    local procedure HalfHidden(Value: Integer): Text
    begin
        exit('own');
    end;

    local procedure Count(): Integer
    begin
        exit(77);
    end;

    [TryFunction]
    local procedure TryBoth()
    begin
        Error('own');
    end;

    local procedure NoteCaller()
    begin
        Found := 'own';
    end;

    local procedure DeleteAll()
    begin
        Found := 'own';
    end;

    var
        Found: Text;
}

codeunit 94671 "LT ImplWith Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ImplicitWith_OnRun_Call_RunsTheTables()
    // CLAIM: in OnRun, a call: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'call';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table', Row.Result, 'call');
    end;

    [Test]
    procedure ImplicitWith_OnRun_NoParentheses_RunsTheTables()
    // CLAIM: in OnRun, a call without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'no parentheses';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table', Row.Result, 'no parentheses');
    end;

    [Test]
    procedure ImplicitWith_OnRun_Parameter_RunsTheTables()
    // CLAIM: in OnRun, a call with a parameter: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'parameter';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table5', Row.Result, 'parameter');
    end;

    [Test]
    procedure ImplicitWith_OnRun_AsArgument_RunsTheTables()
    // CLAIM: in OnRun, a call as the argument of another one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'argument';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table1', Row.Result, 'argument');
    end;

    [Test]
    procedure ImplicitWith_OnRun_Statement_RunsTheTables()
    // CLAIM: in OnRun, a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'statement';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table', Row.Result, 'statement');
    end;

    [Test]
    procedure ImplicitWith_OnRun_StatementNoParentheses_RunsTheTables()
    // CLAIM: in OnRun, a statement without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'statement only';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table', Row.Result, 'statement only');
    end;

    [Test]
    procedure ImplicitWith_OnRun_TableExtensionProcedure_RunsTheTables()
    // CLAIM: in OnRun, a procedure of a table extension: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'extension';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table', Row.Result, 'extension');
    end;

    [Test]
    procedure ImplicitWith_OnRun_InternalProcedure_RunsTheTables()
    // CLAIM: in OnRun, an internal procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'internal';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table', Row.Result, 'internal');
    end;

    [Test]
    procedure ImplicitWith_OnRun_ProtectedProcedure_RunsTheOwn()
    // CLAIM: in OnRun, a protected procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'protected';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'protected');
    end;

    [Test]
    procedure ImplicitWith_OnRun_ProtectedProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in OnRun, a protected procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'protected only';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'protected only');
    end;

    [Test]
    procedure ImplicitWith_OnRun_LocalProcedure_RunsTheOwn()
    // CLAIM: in OnRun, a local procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'local';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'local');
    end;

    [Test]
    procedure ImplicitWith_OnRun_LocalProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in OnRun, a local procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'local only';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'local only');
    end;

    [Test]
    procedure ImplicitWith_OnRun_Overloads_RunsTheTables()
    // CLAIM: in OnRun, one of two overloads: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'overloads';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table text', Row.Result, 'overloads');
    end;

    [Test]
    procedure ImplicitWith_OnRun_VisibleOverload_RunsTheTables()
    // CLAIM: in OnRun, an overload beside a local one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'visible overload';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table', Row.Result, 'visible overload');
    end;

    [Test]
    procedure ImplicitWith_OnRun_TryFunctionInCondition_RunsTheTables()
    // CLAIM: in OnRun, a TryFunction in a condition: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'try condition';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('table succeeds', Row.Result, 'try condition');
    end;

    [Test]
    procedure ImplicitWith_OnRun_TryFunctionAssigned_RunsTheTables()
    // CLAIM: in OnRun, a TryFunction whose result is assigned: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'try assigned';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('true', Row.Result, 'try assigned');
    end;

    [Test]
    procedure ImplicitWith_OnRun_BuiltIn_RunsTheBuiltIn()
    // CLAIM: in OnRun, a built-in method: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'built-in';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('1', Row.Result, 'built-in');
    end;

    [Test]
    procedure ImplicitWith_OnRun_BuiltInNoParentheses_RunsTheBuiltIn()
    // CLAIM: in OnRun, a built-in method without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'built-in only';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('1', Row.Result, 'built-in only');
    end;

    [Test]
    procedure ImplicitWith_OnRun_SystemFunction_RunsTheTables()
    // CLAIM: in OnRun, a name that is a system function too and no procedure of the object: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'system function';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('1000', Row.Result, 'system function');
    end;

    [Test]
    procedure ImplicitWith_OnRun_BuiltInStatement_RunsTheBuiltIn()
    // CLAIM: in OnRun, a built-in method as a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'built-in statement';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('gone', Row.Result, 'built-in statement');
    end;

    [Test]
    procedure ImplicitWith_OnRun_This_RunsTheOwn()
    // CLAIM: in OnRun, a call on this: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'this';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'this');
    end;

    [Test]
    procedure ImplicitWith_OnRun_InProcedureOutsideOnRun_RunsTheOwn()
    // CLAIM: in OnRun, a call in another procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
    begin
        Initialize();

        Row.Result := 'in procedure';
        Row.Insert();
        Codeunit.Run(Codeunit::"LT ImplWith Code", Row);

        Assert.AreEqual('own', Row.Result, 'in procedure');
    end;

    [Test]
    procedure ImplicitWith_Page_Call_RunsTheTables()
    // CLAIM: in a page procedure, a call: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('call'), 'call');
    end;

    [Test]
    procedure ImplicitWith_Page_NoParentheses_RunsTheTables()
    // CLAIM: in a page procedure, a call without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('no parentheses'), 'no parentheses');
    end;

    [Test]
    procedure ImplicitWith_Page_Parameter_RunsTheTables()
    // CLAIM: in a page procedure, a call with a parameter: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table5', Caller.Calculate('parameter'), 'parameter');
    end;

    [Test]
    procedure ImplicitWith_Page_AsArgument_RunsTheTables()
    // CLAIM: in a page procedure, a call as the argument of another one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table1', Caller.Calculate('argument'), 'argument');
    end;

    [Test]
    procedure ImplicitWith_Page_Statement_RunsTheTables()
    // CLAIM: in a page procedure, a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('statement'), 'statement');
    end;

    [Test]
    procedure ImplicitWith_Page_StatementNoParentheses_RunsTheTables()
    // CLAIM: in a page procedure, a statement without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('statement only'), 'statement only');
    end;

    [Test]
    procedure ImplicitWith_Page_TableExtensionProcedure_RunsTheTables()
    // CLAIM: in a page procedure, a procedure of a table extension: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('extension'), 'extension');
    end;

    [Test]
    procedure ImplicitWith_Page_InternalProcedure_RunsTheTables()
    // CLAIM: in a page procedure, an internal procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('internal'), 'internal');
    end;

    [Test]
    procedure ImplicitWith_Page_ProtectedProcedure_RunsTheOwn()
    // CLAIM: in a page procedure, a protected procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('protected'), 'protected');
    end;

    [Test]
    procedure ImplicitWith_Page_ProtectedProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a page procedure, a protected procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('protected only'), 'protected only');
    end;

    [Test]
    procedure ImplicitWith_Page_LocalProcedure_RunsTheOwn()
    // CLAIM: in a page procedure, a local procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('local'), 'local');
    end;

    [Test]
    procedure ImplicitWith_Page_LocalProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a page procedure, a local procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('local only'), 'local only');
    end;

    [Test]
    procedure ImplicitWith_Page_Overloads_RunsTheTables()
    // CLAIM: in a page procedure, one of two overloads: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table text', Caller.Calculate('overloads'), 'overloads');
    end;

    [Test]
    procedure ImplicitWith_Page_VisibleOverload_RunsTheTables()
    // CLAIM: in a page procedure, an overload beside a local one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('visible overload'), 'visible overload');
    end;

    [Test]
    procedure ImplicitWith_Page_TryFunctionInCondition_RunsTheTables()
    // CLAIM: in a page procedure, a TryFunction in a condition: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table succeeds', Caller.Calculate('try condition'), 'try condition');
    end;

    [Test]
    procedure ImplicitWith_Page_TryFunctionAssigned_RunsTheTables()
    // CLAIM: in a page procedure, a TryFunction whose result is assigned: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('true', Caller.Calculate('try assigned'), 'try assigned');
    end;

    [Test]
    procedure ImplicitWith_Page_BuiltIn_RunsTheBuiltIn()
    // CLAIM: in a page procedure, a built-in method: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('1', Caller.Calculate('built-in'), 'built-in');
    end;

    [Test]
    procedure ImplicitWith_Page_BuiltInNoParentheses_RunsTheBuiltIn()
    // CLAIM: in a page procedure, a built-in method without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('1', Caller.Calculate('built-in only'), 'built-in only');
    end;

    [Test]
    procedure ImplicitWith_Page_SystemFunction_RunsTheTables()
    // CLAIM: in a page procedure, a name that is a system function too and no procedure of the object: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('1000', Caller.Calculate('system function'), 'system function');
    end;

    [Test]
    procedure ImplicitWith_Page_BuiltInStatement_RunsTheBuiltIn()
    // CLAIM: in a page procedure, a built-in method as a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('gone', Caller.Calculate('built-in statement'), 'built-in statement');
    end;

    [Test]
    procedure ImplicitWith_Page_PageMethodAndOwn_RunsTheTables()
    // CLAIM: in a page procedure, a method of the page that the page and the record declare too: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('page method'), 'page method');
    end;

    [Test]
    procedure ImplicitWith_Page_PageMethod_RunsTheTables()
    // CLAIM: in a page procedure, a method of the page that the record declares too: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('only page method'), 'only page method');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_Call_RunsTheTables()
    // CLAIM: in a page extension, a call: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('call'), 'call');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_NoParentheses_RunsTheTables()
    // CLAIM: in a page extension, a call without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('no parentheses'), 'no parentheses');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_Parameter_RunsTheTables()
    // CLAIM: in a page extension, a call with a parameter: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table5', Caller.Calculate('parameter'), 'parameter');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_AsArgument_RunsTheTables()
    // CLAIM: in a page extension, a call as the argument of another one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table1', Caller.Calculate('argument'), 'argument');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_Statement_RunsTheTables()
    // CLAIM: in a page extension, a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('statement'), 'statement');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_StatementNoParentheses_RunsTheTables()
    // CLAIM: in a page extension, a statement without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('statement only'), 'statement only');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_TableExtensionProcedure_RunsTheTables()
    // CLAIM: in a page extension, a procedure of a table extension: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('extension'), 'extension');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_InternalProcedure_RunsTheTables()
    // CLAIM: in a page extension, an internal procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('internal'), 'internal');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_ProtectedProcedure_RunsTheOwn()
    // CLAIM: in a page extension, a protected procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('protected'), 'protected');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_ProtectedProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a page extension, a protected procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('protected only'), 'protected only');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_LocalProcedure_RunsTheOwn()
    // CLAIM: in a page extension, a local procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('local'), 'local');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_LocalProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a page extension, a local procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('own', Caller.Calculate('local only'), 'local only');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_Overloads_RunsTheTables()
    // CLAIM: in a page extension, one of two overloads: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table text', Caller.Calculate('overloads'), 'overloads');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_VisibleOverload_RunsTheTables()
    // CLAIM: in a page extension, an overload beside a local one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('visible overload'), 'visible overload');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_TryFunctionInCondition_RunsTheTables()
    // CLAIM: in a page extension, a TryFunction in a condition: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table succeeds', Caller.Calculate('try condition'), 'try condition');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_TryFunctionAssigned_RunsTheTables()
    // CLAIM: in a page extension, a TryFunction whose result is assigned: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('true', Caller.Calculate('try assigned'), 'try assigned');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_BuiltIn_RunsTheBuiltIn()
    // CLAIM: in a page extension, a built-in method: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('1', Caller.Calculate('built-in'), 'built-in');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_BuiltInNoParentheses_RunsTheBuiltIn()
    // CLAIM: in a page extension, a built-in method without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('1', Caller.Calculate('built-in only'), 'built-in only');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_SystemFunction_RunsTheTables()
    // CLAIM: in a page extension, a name that is a system function too and no procedure of the object: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('1000', Caller.Calculate('system function'), 'system function');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_BuiltInStatement_RunsTheBuiltIn()
    // CLAIM: in a page extension, a built-in method as a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('gone', Caller.Calculate('built-in statement'), 'built-in statement');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_PageMethodAndOwn_RunsTheTables()
    // CLAIM: in a page extension, a method of the page that the page and the record declare too: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('page method'), 'page method');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_PageMethod_RunsTheTables()
    // CLAIM: in a page extension, a method of the page that the record declares too: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('only page method'), 'only page method');
    end;

    [Test]
    procedure ImplicitWith_PageExtension_ProcedureOfTheBasePage_RunsTheTables()
    // CLAIM: in a page extension, a procedure of the base page: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Page "LT ImplWith Base";
    begin
        Initialize();

        Row.Insert();

        Assert.AreEqual('table', Caller.Calculate('base page'), 'base page');
    end;

    [Test]
    procedure ImplicitWith_Report_Call_RunsTheTables()
    // CLAIM: in a report data item trigger, a call: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('call');
        asserterror Caller.Run();

        Assert.AreEqual('table', GetLastErrorText(), 'call');
    end;

    [Test]
    procedure ImplicitWith_Report_NoParentheses_RunsTheTables()
    // CLAIM: in a report data item trigger, a call without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('no parentheses');
        asserterror Caller.Run();

        Assert.AreEqual('table', GetLastErrorText(), 'no parentheses');
    end;

    [Test]
    procedure ImplicitWith_Report_Parameter_RunsTheTables()
    // CLAIM: in a report data item trigger, a call with a parameter: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('parameter');
        asserterror Caller.Run();

        Assert.AreEqual('table5', GetLastErrorText(), 'parameter');
    end;

    [Test]
    procedure ImplicitWith_Report_AsArgument_RunsTheTables()
    // CLAIM: in a report data item trigger, a call as the argument of another one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('argument');
        asserterror Caller.Run();

        Assert.AreEqual('table1', GetLastErrorText(), 'argument');
    end;

    [Test]
    procedure ImplicitWith_Report_Statement_RunsTheTables()
    // CLAIM: in a report data item trigger, a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('statement');
        asserterror Caller.Run();

        Assert.AreEqual('table', GetLastErrorText(), 'statement');
    end;

    [Test]
    procedure ImplicitWith_Report_StatementNoParentheses_RunsTheTables()
    // CLAIM: in a report data item trigger, a statement without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('statement only');
        asserterror Caller.Run();

        Assert.AreEqual('table', GetLastErrorText(), 'statement only');
    end;

    [Test]
    procedure ImplicitWith_Report_TableExtensionProcedure_RunsTheTables()
    // CLAIM: in a report data item trigger, a procedure of a table extension: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('extension');
        asserterror Caller.Run();

        Assert.AreEqual('table', GetLastErrorText(), 'extension');
    end;

    [Test]
    procedure ImplicitWith_Report_InternalProcedure_RunsTheTables()
    // CLAIM: in a report data item trigger, an internal procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('internal');
        asserterror Caller.Run();

        Assert.AreEqual('table', GetLastErrorText(), 'internal');
    end;

    [Test]
    procedure ImplicitWith_Report_ProtectedProcedure_RunsTheOwn()
    // CLAIM: in a report data item trigger, a protected procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('protected');
        asserterror Caller.Run();

        Assert.AreEqual('own', GetLastErrorText(), 'protected');
    end;

    [Test]
    procedure ImplicitWith_Report_ProtectedProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a report data item trigger, a protected procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('protected only');
        asserterror Caller.Run();

        Assert.AreEqual('own', GetLastErrorText(), 'protected only');
    end;

    [Test]
    procedure ImplicitWith_Report_LocalProcedure_RunsTheOwn()
    // CLAIM: in a report data item trigger, a local procedure: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('local');
        asserterror Caller.Run();

        Assert.AreEqual('own', GetLastErrorText(), 'local');
    end;

    [Test]
    procedure ImplicitWith_Report_LocalProcedureNoParentheses_RunsTheOwn()
    // CLAIM: in a report data item trigger, a local procedure without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('local only');
        asserterror Caller.Run();

        Assert.AreEqual('own', GetLastErrorText(), 'local only');
    end;

    [Test]
    procedure ImplicitWith_Report_Overloads_RunsTheTables()
    // CLAIM: in a report data item trigger, one of two overloads: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('overloads');
        asserterror Caller.Run();

        Assert.AreEqual('table text', GetLastErrorText(), 'overloads');
    end;

    [Test]
    procedure ImplicitWith_Report_VisibleOverload_RunsTheTables()
    // CLAIM: in a report data item trigger, an overload beside a local one: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('visible overload');
        asserterror Caller.Run();

        Assert.AreEqual('table', GetLastErrorText(), 'visible overload');
    end;

    [Test]
    procedure ImplicitWith_Report_TryFunctionInCondition_RunsTheTables()
    // CLAIM: in a report data item trigger, a TryFunction in a condition: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('try condition');
        asserterror Caller.Run();

        Assert.AreEqual('table succeeds', GetLastErrorText(), 'try condition');
    end;

    [Test]
    procedure ImplicitWith_Report_TryFunctionAssigned_RunsTheTables()
    // CLAIM: in a report data item trigger, a TryFunction whose result is assigned: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('try assigned');
        asserterror Caller.Run();

        Assert.AreEqual('true', GetLastErrorText(), 'try assigned');
    end;

    [Test]
    procedure ImplicitWith_Report_BuiltIn_RunsTheBuiltIn()
    // CLAIM: in a report data item trigger, a built-in method: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('built-in');
        asserterror Caller.Run();

        Assert.AreEqual('1', GetLastErrorText(), 'built-in');
    end;

    [Test]
    procedure ImplicitWith_Report_BuiltInNoParentheses_RunsTheBuiltIn()
    // CLAIM: in a report data item trigger, a built-in method without parentheses: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('built-in only');
        asserterror Caller.Run();

        Assert.AreEqual('1', GetLastErrorText(), 'built-in only');
    end;

    [Test]
    procedure ImplicitWith_Report_SystemFunction_RunsTheTables()
    // CLAIM: in a report data item trigger, a name that is a system function too and no procedure of the object: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('system function');
        asserterror Caller.Run();

        Assert.AreEqual('1000', GetLastErrorText(), 'system function');
    end;

    [Test]
    procedure ImplicitWith_Report_BuiltInStatement_RunsTheBuiltIn()
    // CLAIM: in a report data item trigger, a built-in method as a statement: what runs when the record and the object both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Report";
    begin
        Initialize();

        Row.Insert();
        Caller.SetForm('built-in statement');
        asserterror Caller.Run();

        Assert.AreEqual('gone', GetLastErrorText(), 'built-in statement');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_Call_RunsTheTables()
    // CLAIM: in the source expression of a report column, Call: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('table', ValueOf(Xml, 'Call'), 'Call');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_Parameter_RunsTheTables()
    // CLAIM: in the source expression of a report column, Parameter: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('table5', ValueOf(Xml, 'Parameter'), 'Parameter');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_TableExtensionProcedure_RunsTheTables()
    // CLAIM: in the source expression of a report column, Extension: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('table', ValueOf(Xml, 'Extension'), 'Extension');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_InternalProcedure_RunsTheTables()
    // CLAIM: in the source expression of a report column, Internal: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('table', ValueOf(Xml, 'Internal'), 'Internal');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_ProtectedProcedure_RunsTheOwn()
    // CLAIM: in the source expression of a report column, Protected: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('own', ValueOf(Xml, 'Protected'), 'Protected');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_LocalProcedure_RunsTheOwn()
    // CLAIM: in the source expression of a report column, Local: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('own', ValueOf(Xml, 'Local'), 'Local');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_Overloads_RunsTheTables()
    // CLAIM: in the source expression of a report column, OneOverload: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('table text', ValueOf(Xml, 'OneOverload'), 'OneOverload');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_BuiltIn_RunsTheBuiltIn()
    // CLAIM: in the source expression of a report column, BuiltIn: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('1', ValueOf(Xml, 'BuiltIn'), 'BuiltIn');
    end;

    [Test]
    procedure ImplicitWith_ReportColumn_SystemFunction_RunsTheTables()
    // CLAIM: in the source expression of a report column, SystemFunction: what runs when the record and the report both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: Report "LT ImplWith Columns";
        Xml: Text;
    begin
        Initialize();

        Row.Insert();
        Xml := SaveAsXml(Caller);

        Assert.AreEqual('1000', ValueOf(Xml, 'SystemFunction'), 'SystemFunction');
    end;

    [Test]
    procedure ImplicitWith_Page_ControlExpression_RunsTheTables()
    // CLAIM: in the source expression of a control: what runs when the record and the page both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: TestPage "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();
        Caller.OpenEdit();

        Assert.AreEqual('table', Caller.FromExpression.Value(), 'ControlExpression');
    end;

    [Test]
    procedure ImplicitWith_Page_PageTrigger_RunsTheTables()
    // CLAIM: in the OnAfterGetRecord trigger: what runs when the record and the page both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: TestPage "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();
        Caller.OpenEdit();

        Assert.AreEqual('table', Caller.FromTrigger.Value(), 'PageTrigger');
    end;

    [Test]
    procedure ImplicitWith_Page_ControlTrigger_RunsTheTables()
    // CLAIM: in the OnValidate trigger of a control: what runs when the record and the page both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: TestPage "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();
        Caller.OpenEdit();
        Caller.FromValidate.SetValue('x');

        Assert.AreEqual('table', Caller.FromValidate.Value(), 'ControlTrigger');
    end;

    [Test]
    procedure ImplicitWith_Page_ActionTrigger_RunsTheTables()
    // CLAIM: in the OnAction trigger: what runs when the record and the page both have the name.
    var
        Row: Record "LT ImplWith Row";
        Caller: TestPage "LT ImplWith Page";
    begin
        Initialize();

        Row.Insert();
        Caller.OpenEdit();
        Caller.FromAction.Invoke();

        Assert.AreEqual('table', Caller.FromValidate.Value(), 'ActionTrigger');
    end;

    local procedure Initialize()
    var
        Row: Record "LT ImplWith Row";
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
    end;

    local procedure SaveAsXml(var Caller: Report "LT ImplWith Columns"): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Source: InStream;
        Xml: Text;
    begin
        TempBlob.CreateOutStream(Out, TextEncoding::UTF8);
        Caller.SaveAs('', ReportFormat::Xml, Out);
        TempBlob.CreateInStream(Source, TextEncoding::UTF8);
        Source.Read(Xml);
        exit(Xml);
    end;

    local procedure ValueOf(Xml: Text; Column: Text): Text
    var
        Start: Text;
    begin
        Start := '<Column name="' + Column + '">';
        Xml := CopyStr(Xml, StrPos(Xml, Start) + StrLen(Start));
        exit(CopyStr(Xml, 1, StrPos(Xml, '<') - 1));
    end;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
}
