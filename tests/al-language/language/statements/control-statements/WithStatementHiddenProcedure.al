// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-simple-statements#with-statements
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none of the shared tables (the access of a table's own procedures is under test)
// BC versions: 27.5+
//
// Area: a procedure of the record of a `with` statement that the calling code cannot access, by caller (table,
// extension, codeunit, page, report), access (local, protected, internal) and by what else has the name (own procedure,
// variable, field, built-in, outer `with`). The basic cells are in WithStatementAmbiguous.al. A name that only an
// inaccessible procedure has does not compile (AL0161).

// local object: the access of its own procedures is under test
table 94658 "LT WithHid Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
        field(3; FieldOfRow; Integer) { }
        field(4; Validated; Integer)
        {
            trigger OnValidate()
            var
                Twin: Record "LT WithHid Row";
            begin
                Twin.Input := 2;
                with Twin do
                    Found := Loc();
            end;
        }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }

    procedure NoParens(var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Twin do
            Result := Loc;
    end;

    procedure AsArgument(var Twin: Record "LT WithHid Row"): Integer
    begin
        with Twin do
            exit(Twice(Loc()));
    end;

    procedure InCondition(var Twin: Record "LT WithHid Row"): Text
    begin
        with Twin do
            if Loc() = 1 then
                exit('current');
        exit('with');
    end;

    procedure FieldAsArgument(var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Twin do
            Result := LocWith(Input);
    end;

    procedure Statement(var Twin: Record "LT WithHid Row"): Integer
    begin
        with Twin do
            Keep;
        exit("Entry No.");
    end;

    procedure BuiltInName(var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Twin do
            Result := Count();
    end;

    procedure PublicOverload(var Twin: Record "LT WithHid Row") Result: Text
    begin
        with Twin do
            Result := Overloaded('x');
    end;

    procedure PublicCallsLocal(var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Twin do
            Result := CallsLoc();
    end;

    procedure ArrayElement(var Twin: Record "LT WithHid Row") Result: Integer
    var
        Rows: array[2] of Record "LT WithHid Row";
    begin
        Rows[2] := Twin;
        with Rows[2] do
            Result := Loc();
    end;

    procedure FunctionResult() Result: Integer
    begin
        with GiveRow() do
            Result := Loc();
    end;

    procedure TemporaryRecord(var Twin: Record "LT WithHid Row") Result: Integer
    var
        TempRow: Record "LT WithHid Row" temporary;
    begin
        TempRow := Twin;
        with TempRow do
            Result := Loc();
    end;

    procedure WithRec() Result: Integer
    begin
        with Rec do
            Result := Loc();
    end;

    procedure InTrigger(): Integer
    begin
        Validate(Validated);
        exit(Found);
    end;

    procedure RaiseEvent(var Twin: Record "LT WithHid Row"): Integer
    var
        Subscriber: Codeunit "LT WithHid Code";
    begin
        BindSubscription(Subscriber);
        with Twin do
            OnLocalEvent();
        exit(Subscriber.GetSenderInput());
    end;

    procedure NestedBothHidden(var Other: Record "LT WithHid Other"; var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Other do
            with Twin do
                Result := Same();
    end;

    procedure NestedOuterPublic(var Visible: Record "LT WithHid Public"; var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Visible do
            with Other do
                Result := Same();
    end;

    procedure OtherNoParens(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := Same;
    end;

    procedure OtherBuiltInName(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := Count();
    end;

    procedure OtherGlobalVariable(var Other: Record "LT WithHid Other") Result: Integer
    begin
        GlobalName := 55;
        with Other do
            Result := GlobalName;
    end;

    procedure OtherField(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := FieldOfRow;
    end;

    procedure OtherSystemFunction(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := StrLen('abc');
    end;

    procedure CallsLoc(): Integer
    begin
        exit(Loc());
    end;

    procedure Overloaded(Value: Text): Text
    begin
        exit('text' + Format(Input));
    end;

    protected procedure BaseProtected(): Integer
    begin
        exit(Input);
    end;

    [IntegrationEvent(true, false)]
    local procedure OnLocalEvent()
    begin
    end;

    local procedure Overloaded(Value: Integer): Text
    begin
        exit('integer' + Format(Input));
    end;

    local procedure Loc(): Integer
    begin
        exit(Input);
    end;

    local procedure LocWith(Value: Integer): Integer
    begin
        exit(Input * 10 + Value);
    end;

    local procedure Twice(Value: Integer): Integer
    begin
        exit(Value * 2 + 1000 * Input);
    end;

    local procedure Keep()
    begin
        "Entry No." := 100 + Input;
    end;

    local procedure Same(): Integer
    begin
        exit(Input);
    end;

    local procedure Count(): Integer
    begin
        exit(700 + Input);
    end;

    local procedure GiveRow() Row: Record "LT WithHid Row"
    begin
        Row.Input := 2;
    end;

    var
        GlobalName: Integer;
        Found: Integer;
}

// local object: the access of its own procedures is under test
tableextension 94659 "LT WithHid Row Ext A" extends "LT WithHid Row"
{
    procedure ExtProtectedOfBase(var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Twin do
            Result := BaseProtected();
    end;

    procedure ExtNestedOuterProtected(var Twin: Record "LT WithHid Row"; var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Twin do
            with Other do
                Result := ExtProtected();
    end;

    protected procedure ExtProtected(): Integer
    begin
        exit(Input);
    end;

    local procedure ExtLocal(): Integer
    begin
        exit(Input);
    end;
}

// local object: the access of its own procedures is under test
tableextension 94660 "LT WithHid Row Ext B" extends "LT WithHid Row"
{
    procedure ExtProtectedOfSibling(var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Twin do
            Result := ExtProtected();
    end;

    procedure ExtLocalOfSibling(var Twin: Record "LT WithHid Row") Result: Integer
    begin
        with Twin do
            Result := ExtLocal();
    end;

    local procedure ExtLocal(): Integer
    begin
        exit(40 + Input);
    end;
}

// local object: the access of its own procedures is under test
table 94679 "LT WithHid Other"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }

    protected procedure SameProtected(): Integer
    begin
        exit(Input);
    end;

    internal procedure SameInternal(): Integer
    begin
        exit(Input);
    end;

    local procedure Same(): Integer
    begin
        exit(Input);
    end;

    local procedure Count(): Integer
    begin
        exit(700 + Input);
    end;

    local procedure GlobalName(): Integer
    begin
        exit(Input);
    end;

    local procedure FieldOfRow(): Integer
    begin
        exit(Input);
    end;

    local procedure StrLen(Value: Text): Integer
    begin
        exit(800 + Input);
    end;

    local procedure ExtProtected(): Integer
    begin
        exit(Input);
    end;

    local procedure LocalName(): Integer
    begin
        exit(Input);
    end;

    local procedure TakesInteger(Value: Integer): Text
    begin
        exit('hidden' + Format(Input));
    end;

    local procedure Keep()
    begin
        "Entry No." := 9;
    end;
}

// local object: the access of its own procedures is under test
tableextension 94662 "LT WithHid Other Ext" extends "LT WithHid Other"
{
    protected procedure SameExtProtected(): Integer
    begin
        exit(Input);
    end;

    local procedure SameExtLocal(): Integer
    begin
        exit(Input);
    end;
}

// local object: the access of its own procedures is under test
table 94663 "LT WithHid Public"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
        field(3; "Stored Result"; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }

    procedure Same(): Integer
    begin
        exit(Input);
    end;
}

// local object: the access of a procedure of a table in another app is under test
tableextension 94664 "LT WithHid XA Ext" extends "XA WithHid Row"
{
    procedure WithHidProtected(var Twin: Record "XA WithHid Row") Result: Integer
    begin
        with Twin do
            Result := SameProtected();
    end;
}

// local object: a codeunit with procedures of the same names is the caller under test
codeunit 94665 "LT WithHid Code"
{
    TableNo = "LT WithHid Public";
    EventSubscriberInstance = Manual;

    trigger OnRun()
    var
        Other: Record "LT WithHid Other";
    begin
        Other.Input := 3;
        with Other do
            Rec."Stored Result" := SameProtected();
    end;

    procedure NoParens(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := Same;
    end;

    procedure Statement(var Other: Record "LT WithHid Other"): Text
    begin
        with Other do
            Keep();
        exit(StrSubstNo('%1/%2', Kept, Other."Entry No."));
    end;

    procedure LocalOfExtension(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := SameExtLocal();
    end;

    procedure ProtectedOfExtension(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := SameExtProtected();
    end;

    procedure BuiltInName(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := Count();
    end;

    procedure InternalOfSameApp(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := SameInternal();
    end;

    procedure ArrayElement(var Other: Record "LT WithHid Other") Result: Integer
    var
        Rows: array[2] of Record "LT WithHid Other";
    begin
        Rows[2] := Other;
        with Rows[2] do
            Result := Same();
    end;

    procedure GlobalVariable(var Other: Record "LT WithHid Other") Result: Integer
    begin
        GlobalName := 66;
        with Other do
            Result := GlobalName;
    end;

    procedure LocalVariable(var Other: Record "LT WithHid Other") Result: Integer
    var
        LocalName: Integer;
    begin
        LocalName := 67;
        with Other do
            Result := LocalName;
    end;

    procedure BesideField(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := Same() + Input;
    end;

    procedure WithParameter(var Other: Record "LT WithHid Other") Result: Text
    begin
        with Other do
            Result := TakesInteger(5);
    end;

    procedure OfOtherApp(var Foreign: Record "XA WithHid Row") Result: Text
    begin
        with Foreign do
            Result := StrSubstNo('internal %1 local %2 protected %3 public %4', SameInternal(), Same(), SameProtected(), SamePublic());
    end;

    procedure BuiltInNameOfOtherApp(var Foreign: Record "XA WithHid Row") Result: Integer
    begin
        with Foreign do
            Result := Count();
    end;

    procedure GetSenderInput(): Integer
    begin
        exit(SenderInput);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT WithHid Row", 'OnLocalEvent', '', false, false)]
    local procedure KeepSender(var Sender: Record "LT WithHid Row")
    begin
        SenderInput := Sender.Input;
    end;

    local procedure Same(): Integer
    begin
        exit(77);
    end;

    local procedure SameExtLocal(): Integer
    begin
        exit(78);
    end;

    local procedure SameExtProtected(): Integer
    begin
        exit(79);
    end;

    local procedure SameInternal(): Integer
    begin
        exit(81);
    end;

    local procedure SameProtected(): Integer
    begin
        exit(83);
    end;

    local procedure SamePublic(): Integer
    begin
        exit(84);
    end;

    local procedure Count(): Integer
    begin
        exit(85);
    end;

    local procedure TakesInteger(Value: Integer): Text
    begin
        exit('own' + Format(Value));
    end;

    local procedure Keep()
    begin
        Kept := 1;
    end;

    var
        GlobalName: Integer;
        Kept: Integer;
        SenderInput: Integer;
}

// local object: a codeunit with TableNo is the caller under test
codeunit 94659 "LT WithHid On Run"
{
    TableNo = "LT WithHid Public";

    trigger OnRun()
    var
        Other: Record "LT WithHid Other";
    begin
        Other.Input := 3;
        with Other do
            Rec."Stored Result" := Same();
    end;

    local procedure Same(): Integer
    begin
        exit(77);
    end;
}

// local object: a page is the caller under test
page 94657 "LT WithHid Page"
{
    PageType = Card;
    SourceTable = "LT WithHid Public";

    procedure Calculate(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := SameProtected();
    end;

    procedure CalculateImplicit(var Other: Record "LT WithHid Other") Result: Integer
    begin
        Rec.Input := 4;
        with Other do
            Result := Same();
    end;

    local procedure SameProtected(): Integer
    begin
        exit(91);
    end;

    local procedure Same(): Integer
    begin
        exit(92);
    end;
}

// local object: a report is the caller under test
report 94667 "LT WithHid Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Visible; "LT WithHid Public")
        {
            trigger OnAfterGetRecord()
            var
                Other: Record "LT WithHid Other";
            begin
                Other.Input := 3;
                with Other do
                    Visible."Stored Result" := SameProtected();
                Visible.Modify();
            end;
        }
    }

    procedure Calculate(var Other: Record "LT WithHid Other") Result: Integer
    begin
        with Other do
            Result := SameProtected();
    end;

    local procedure SameProtected(): Integer
    begin
        exit(93);
    end;
}

codeunit 94657 "LT WithHid Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure With_Hidden_SameTable_NoParentheses_RunsOnCurrentRecord()
    // CLAIM: a local procedure named without parentheses runs on the current record.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1, Row.NoParens(Twin), 'SameTable_NoParentheses_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_AsArgument_RunsOnCurrentRecord()
    // CLAIM: two nested local calls both run on the current record.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1002, Row.AsArgument(Twin), 'SameTable_AsArgument_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_InCondition_RunsOnCurrentRecord()
    // CLAIM: a local procedure in an if condition runs on the current record.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual('current', Row.InCondition(Twin), 'SameTable_InCondition_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_ArgumentIsField_ComesFromWithRecord()
    // CLAIM: the argument is a field of the with record, the procedure runs on the current record.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(12, Row.FieldAsArgument(Twin), 'SameTable_ArgumentIsField_ComesFromWithRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_Statement_WritesCurrentRecord()
    // CLAIM: a local procedure called as a statement without parentheses writes the current record.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(101, Row.Statement(Twin), 'SameTable_Statement_WritesCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_NamedLikeBuiltIn_IsTheBuiltIn()
    // CLAIM: a local procedure named Count is passed over and the built-in Count of the with record runs.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;
        Row.DeleteAll();
        Row.Insert();

        Assert.AreEqual(1, Row.BuiltInName(Twin), 'SameTable_NamedLikeBuiltIn_IsTheBuiltIn');
    end;

    [Test]
    procedure With_Hidden_SameTable_PublicOverloadBesideLocalOne_IsMember()
    // CLAIM: the public overload beside a local one stays a member of the with record.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual('text2', Row.PublicOverload(Twin), 'SameTable_PublicOverloadBesideLocalOne_IsMember');
    end;

    [Test]
    procedure With_Hidden_SameTable_PublicCallsLocal_BothOnWithRecord()
    // CLAIM: a public procedure of the with record calls its own local one on the same record.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(2, Row.PublicCallsLocal(Twin), 'SameTable_PublicCallsLocal_BothOnWithRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_ArrayElement_RunsOnCurrentRecord()
    // CLAIM: the with record is an element of an array.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1, Row.ArrayElement(Twin), 'SameTable_ArrayElement_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_FunctionResult_RunsOnCurrentRecord()
    // CLAIM: the with record is the result of a function.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1, Row.FunctionResult(), 'SameTable_FunctionResult_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_Temporary_RunsOnCurrentRecord()
    // CLAIM: the with record is temporary.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1, Row.TemporaryRecord(Twin), 'SameTable_Temporary_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_WithRec_RunsOnCurrentRecord()
    // CLAIM: with Rec do gives the same as no with.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1, Row.WithRec(), 'SameTable_WithRec_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_InTableTrigger_RunsOnCurrentRecord()
    // CLAIM: the statement stands in the OnValidate trigger of the table.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1, Row.InTrigger(), 'SameTable_InTableTrigger_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_SameTable_LocalEventPublisher_SenderIsCurrentRecord()
    // CLAIM: a local event publisher raised in a with has the current record as its sender.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(1, Row.RaiseEvent(Twin), 'SameTable_LocalEventPublisher_SenderIsCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_Extension_ProtectedOfBaseTable_IsMember()
    // CLAIM: a protected procedure of the base table is a member in the code of an extension.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(2, Row.ExtProtectedOfBase(Twin), 'Extension_ProtectedOfBaseTable_IsMember');
    end;

    [Test]
    procedure With_Hidden_Extension_ProtectedOfOtherExtension_IsMember()
    // CLAIM: a protected procedure of another extension is a member in the code of an extension.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(2, Row.ExtProtectedOfSibling(Twin), 'Extension_ProtectedOfOtherExtension_IsMember');
    end;

    [Test]
    procedure With_Hidden_Extension_LocalOfOtherExtension_CallsOwn()
    // CLAIM: a local procedure of another extension is passed over for the own one of that name.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;

        Assert.AreEqual(41, Row.ExtLocalOfSibling(Twin), 'Extension_LocalOfOtherExtension_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Nested_BothHidden_RunsOnCurrentRecord()
    // CLAIM: both nested with records have a hidden procedure of the name.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;
        Other.Input := 3;

        Assert.AreEqual(1, Row.NestedBothHidden(Other, Twin), 'Nested_BothHidden_RunsOnCurrentRecord');
    end;

    [Test]
    procedure With_Hidden_Nested_OuterPublic_RunsOnOuterRecord()
    // CLAIM: the inner with record hides the procedure, the outer one has a public one.
    var
        Row: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
        Visible: Record "LT WithHid Public";
    begin
        Initialize();

        Row.Input := 1;
        Other.Input := 3;
        Visible.Input := 4;

        Assert.AreEqual(4, Row.NestedOuterPublic(Visible, Other), 'Nested_OuterPublic_RunsOnOuterRecord');
    end;

    [Test]
    procedure With_Hidden_Extension_NestedOuterProtected_RunsOnOuterRecord()
    // CLAIM: the inner with record hides the procedure, the outer one is a record of the extended table with a protected one.
    var
        Row: Record "LT WithHid Row";
        Twin: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Row.Input := 1;
        Twin.Input := 2;
        Other.Input := 3;

        Assert.AreEqual(2, Row.ExtNestedOuterProtected(Twin, Other), 'Extension_NestedOuterProtected_RunsOnOuterRecord');
    end;

    [Test]
    procedure With_Hidden_OtherTable_NoParentheses_CallsOwn()
    // CLAIM: a local procedure of another table is passed over for the own one.
    var
        Row: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Row.Input := 1;
        Other.Input := 3;

        Assert.AreEqual(1, Row.OtherNoParens(Other), 'OtherTable_NoParentheses_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_OtherTable_NamedLikeBuiltIn_IsTheBuiltIn()
    // CLAIM: a local procedure Count of another table is passed over and the built-in Count of the with record runs, not the own one.
    var
        Row: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Row.Input := 1;
        Other.Input := 3;
        Other.DeleteAll();
        Other.Insert();

        Assert.AreEqual(1, Row.OtherBuiltInName(Other), 'OtherTable_NamedLikeBuiltIn_IsTheBuiltIn');
    end;

    [Test]
    procedure With_Hidden_OtherTable_OwnGlobalVariable_IsRead()
    // CLAIM: a local procedure is passed over for a global variable of the calling table.
    var
        Row: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Row.Input := 1;
        Other.Input := 3;

        Assert.AreEqual(55, Row.OtherGlobalVariable(Other), 'OtherTable_OwnGlobalVariable_IsRead');
    end;

    [Test]
    procedure With_Hidden_OtherTable_OwnField_IsRead()
    // CLAIM: a local procedure is passed over for a field of the calling table.
    var
        Row: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Row.Input := 1;
        Other.Input := 3;
        Row.FieldOfRow := 56;

        Assert.AreEqual(56, Row.OtherField(Other), 'OtherTable_OwnField_IsRead');
    end;

    [Test]
    procedure With_Hidden_OtherTable_SystemFunction_IsCalled()
    // CLAIM: a local procedure named StrLen is passed over for the system function.
    var
        Row: Record "LT WithHid Row";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Row.Input := 1;
        Other.Input := 3;

        Assert.AreEqual(3, Row.OtherSystemFunction(Other), 'OtherTable_SystemFunction_IsCalled');
    end;

    [Test]
    procedure With_Hidden_Codeunit_NoParentheses_CallsOwn()
    // CLAIM: a local procedure of the table is passed over for the one of the codeunit.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(77, Caller.NoParens(Other), 'Codeunit_NoParentheses_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_Statement_CallsOwn()
    // CLAIM: the call as a statement runs the procedure of the codeunit and leaves the record alone.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual('1/0', Caller.Statement(Other), 'Codeunit_Statement_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_LocalOfExtension_CallsOwn()
    // CLAIM: a local procedure of a table extension is passed over.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(78, Caller.LocalOfExtension(Other), 'Codeunit_LocalOfExtension_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_ProtectedOfExtension_CallsOwn()
    // CLAIM: a protected procedure of a table extension is passed over.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(79, Caller.ProtectedOfExtension(Other), 'Codeunit_ProtectedOfExtension_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_NamedLikeBuiltIn_IsTheBuiltIn()
    // CLAIM: a local procedure Count of the table is passed over and the built-in Count runs, not the one of the codeunit.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;
        Other.DeleteAll();
        Other.Insert();

        Assert.AreEqual(1, Caller.BuiltInName(Other), 'Codeunit_NamedLikeBuiltIn_IsTheBuiltIn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_InternalOfSameApp_IsMember()
    // CLAIM: an internal procedure of the same app is a member of the with record.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(3, Caller.InternalOfSameApp(Other), 'Codeunit_InternalOfSameApp_IsMember');
    end;

    [Test]
    procedure With_Hidden_Codeunit_ArrayElement_CallsOwn()
    // CLAIM: the with record is an element of an array.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(77, Caller.ArrayElement(Other), 'Codeunit_ArrayElement_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_GlobalVariable_IsRead()
    // CLAIM: a local procedure of the table is passed over for a global variable.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(66, Caller.GlobalVariable(Other), 'Codeunit_GlobalVariable_IsRead');
    end;

    [Test]
    procedure With_Hidden_Codeunit_LocalVariable_IsRead()
    // CLAIM: a local procedure of the table is passed over for a local variable.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(67, Caller.LocalVariable(Other), 'Codeunit_LocalVariable_IsRead');
    end;

    [Test]
    procedure With_Hidden_Codeunit_FieldInSameExpression_ComesFromWithRecord()
    // CLAIM: the procedure is the one of the codeunit, the field beside it is the one of the with record.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(80, Caller.BesideField(Other), 'Codeunit_FieldInSameExpression_ComesFromWithRecord');
    end;

    [Test]
    procedure With_Hidden_Codeunit_WithParameter_CallsOwn()
    // CLAIM: a local procedure with a parameter is passed over for the one of the codeunit.
    var
        Caller: Codeunit "LT WithHid Code";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual('own5', Caller.WithParameter(Other), 'Codeunit_WithParameter_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_OnRunWithTableNo_CallsOwn()
    // CLAIM: the statement stands in the OnRun trigger of a codeunit with TableNo.
    var
        Visible: Record "LT WithHid Public";
    begin
        Initialize();

        Visible.Input := 4;
        Codeunit.Run(Codeunit::"LT WithHid Code", Visible);

        Assert.AreEqual(83, Visible."Stored Result", 'Codeunit_OnRunWithTableNo_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_OnRunWithTableNo_ImplicitRecordFirst()
    // CLAIM: the implicit record of OnRun has a public procedure of the name, and the codeunit one too.
    var
        Visible: Record "LT WithHid Public";
    begin
        Initialize();

        Visible.Input := 4;
        Codeunit.Run(Codeunit::"LT WithHid On Run", Visible);

        Assert.AreEqual(4, Visible."Stored Result", 'Codeunit_OnRunWithTableNo_ImplicitRecordFirst');
    end;

    [Test]
    procedure With_Hidden_Codeunit_InternalOfOtherApp_CallsOwn()
    // CLAIM: an internal procedure of an app that grants nothing is passed over, a public one is a member.
    var
        Caller: Codeunit "LT WithHid Code";
        Foreign: Record "XA WithHid Row";
    begin
        Initialize();

        Foreign.Input := 2;

        Assert.AreEqual('internal 81 local 77 protected 83 public 2', Caller.OfOtherApp(Foreign), 'Codeunit_InternalOfOtherApp_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Codeunit_InternalOfOtherAppNamedLikeBuiltIn_IsTheBuiltIn()
    // CLAIM: an internal Count of an app that grants nothing is passed over for the built-in.
    var
        Caller: Codeunit "LT WithHid Code";
        Foreign: Record "XA WithHid Row";
    begin
        Initialize();

        Foreign.Input := 2;
        Foreign.DeleteAll();
        Foreign.Insert();

        Assert.AreEqual(1, Caller.BuiltInNameOfOtherApp(Foreign), 'Codeunit_InternalOfOtherAppNamedLikeBuiltIn_IsTheBuiltIn');
    end;

    [Test]
    procedure With_Hidden_Extension_ProtectedOfTableInOtherApp_IsMember()
    // CLAIM: a protected procedure of a table in another app is a member in the code of an extension of it.
    var
        Foreign: Record "XA WithHid Row";
        ForeignTwin: Record "XA WithHid Row";
    begin
        Initialize();

        Foreign.Input := 1;
        ForeignTwin.Input := 2;

        Assert.AreEqual(2, Foreign.WithHidProtected(ForeignTwin), 'Extension_ProtectedOfTableInOtherApp_IsMember');
    end;

    [Test]
    procedure With_Hidden_Page_CallsOwn()
    // CLAIM: a procedure in a page calls the one of the page.
    var
        CallerPage: Page "LT WithHid Page";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(91, CallerPage.Calculate(Other), 'Page_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_Page_ImplicitRecordFirst()
    // CLAIM: the source record of the page has a public procedure of the name, and the page one too.
    var
        CallerPage: Page "LT WithHid Page";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(4, CallerPage.CalculateImplicit(Other), 'Page_ImplicitRecordFirst');
    end;

    [Test]
    procedure With_Hidden_Report_CallsOwn()
    // CLAIM: a procedure in a report calls the one of the report.
    var
        CallerReport: Report "LT WithHid Report";
        Other: Record "LT WithHid Other";
    begin
        Initialize();

        Other.Input := 3;

        Assert.AreEqual(93, CallerReport.Calculate(Other), 'Report_CallsOwn');
    end;

    [Test]
    procedure With_Hidden_ReportDataItemTrigger_CallsOwn()
    // CLAIM: the statement stands in the OnAfterGetRecord trigger of a data item.
    var
        CallerReport: Report "LT WithHid Report";
        Visible: Record "LT WithHid Public";
    begin
        Initialize();

        Visible.DeleteAll();
        Visible.Insert();
        CallerReport.Run();
        Visible.Find();

        Assert.AreEqual(93, Visible."Stored Result", 'ReportDataItemTrigger_CallsOwn');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
}
