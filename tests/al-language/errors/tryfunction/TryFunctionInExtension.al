// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-tryfunction-attribute
// Scope: in-scope (Cloud-compatible)
// Area: the result of a [TryFunction] that a table extension, page extension or report extension declares, assigned to a
//   Boolean, and of one with an xRec argument in a table and a page: the declaring object, the caller (trigger, procedure, another extension, an extension of another app),
//   the target, the kind of procedure, and the record of a with statement (assigned, condition, statement).
// Not here: a target that is no Boolean does not compile (must-not-compile 6223, 6408), nor does a function the caller cannot see (6405 to 6407).
// local object: the extension objects that declare the try functions are under test
// Fixtures used: Assert, ALTFixtureCleanup, ERR TryFx Row (AL Internals Test Fixture)
// BC versions: 27.5+

table 94605 "ERR TryExt Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
        field(3; "Base Write"; Boolean)
        {
            trigger OnValidate()
            var
                Ok: Boolean;
            begin
                Ok := TryModifyBase(xRec, false);
                "Base Write" := Ok;
            end;
        }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    [TryFunction]
    local procedure TryModifyBase(var Row: Record "ERR TryExt Row"; RunTrigger: Boolean)
    begin
        Row.Modify(RunTrigger);
    end;

    [TryFunction]
    procedure TryBase(Value: Integer)
    begin
        if Value < 0 then
            Error('base %1', Value);
    end;
}

tableextension 94606 "ERR TryExt Row Ext" extends "ERR TryExt Row"
{
    fields
    {
        field(94606; "Ext Input"; Integer)
        {
            trigger OnValidate()
            var
                Ok: Boolean;
            begin
                Ok := TryLocal("Ext Input");
                "Ext Result" := Ok;
            end;
        }
        field(94607; "Ext Result"; Boolean) { }
        field(94608; "Insert Result"; Boolean) { }
        field(94609; "Ext Write"; Boolean)
        {
            trigger OnValidate()
            begin
                "Ext Result" := TryModify(xRec, false);
            end;
        }
    }

    trigger OnBeforeInsert()
    begin
        "Insert Result" := TryLocal(Input);
    end;

    var
        GlobalOk: Boolean;

    procedure AssignLocalVariable(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryLocal(Value);
        exit(Ok);
    end;

    procedure AssignGlobalVariable(Value: Integer): Boolean
    begin
        GlobalOk := TryLocal(Value);
        exit(GlobalOk);
    end;

    procedure AssignReturnValue(Value: Integer) Ok: Boolean
    begin
        Ok := TryLocal(Value);
    end;

    procedure AssignNoArguments(): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryFails();
        exit(Ok);
    end;

    procedure AssignInternal(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryInternal(Value);
        exit(Ok);
    end;

    procedure AssignPublic(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryPublic(Value);
        exit(Ok);
    end;

    procedure AssignBase(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryBase(Value);
        exit(Ok);
    end;

    procedure AssignOverloadText(Value: Text): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryOverload(Value);
        exit(Ok);
    end;

    procedure AssignOverloadInteger(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryOverload(Value);
        exit(Ok);
    end;

    procedure AssignVarArgument(Value: Integer; var Changed: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryVar(Value, Changed);
        exit(Ok);
    end;

    procedure AssignProtected(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryProtected(Value);
        exit(Ok);
    end;

    procedure AssignProtectedInWith(var Other: Record "ERR TryExt Row"): Boolean
    var
        Ok: Boolean;
    begin
        with Other do
            Ok := TryProtectedInput();
        exit(Ok);
    end;

    [TryFunction]
    local procedure TryLocal(Value: Integer)
    begin
        if Value < 0 then
            Error('table extension %1', Value);
    end;

    [TryFunction]
    local procedure TryFails()
    begin
        Error('no arguments');
    end;

    [TryFunction]
    internal procedure TryInternal(Value: Integer)
    begin
        if Value < 0 then
            Error('internal %1', Value);
    end;

    [TryFunction]
    procedure TryPublic(Value: Integer)
    begin
        if Value < 0 then
            Error('public %1', Value);
    end;

    [TryFunction]
    protected procedure TryProtected(Value: Integer)
    begin
        if Value < 0 then
            Error('protected %1', Value);
    end;

    [TryFunction]
    protected procedure TryProtectedInput()
    begin
        if Input < 0 then
            Error('protected input %1', Input);
    end;

    [TryFunction]
    internal procedure TryInternalInput()
    begin
        if Input < 0 then
            Error('internal input %1', Input);
    end;

    [TryFunction]
    local procedure TryOverload(Value: Text)
    begin
        if Value = 'bad' then
            Error('overload text %1', Value);
    end;

    [TryFunction]
    local procedure TryOverload(Value: Integer)
    begin
        if Value < 0 then
            Error('overload integer %1', Value);
    end;

    [TryFunction]
    local procedure TryVar(Value: Integer; var Changed: Integer)
    begin
        Changed := Value;
        if Value < 0 then
            Error('var %1', Value);
    end;

    [TryFunction]
    local procedure TryModify(var Row: Record "ERR TryExt Row"; RunTrigger: Boolean)
    begin
        Row.Modify(RunTrigger);
    end;
}

tableextension 94607 "ERR TryExt Row Second" extends "ERR TryExt Row"
{
    procedure AssignOfOtherExtension(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryPublic(Value);
        exit(Ok);
    end;

    procedure AssignProtectedOfOtherExtension(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryProtected(Value);
        exit(Ok);
    end;

    procedure AssignInternalOfOtherExtension(Value: Integer): Boolean
    var
        Ok: Boolean;
    begin
        Ok := TryInternal(Value);
        exit(Ok);
    end;

    procedure AssignProtectedOfOtherExtensionInWith(var Other: Record "ERR TryExt Row"): Boolean
    var
        Ok: Boolean;
    begin
        with Other do
            Ok := TryProtectedInput();
        exit(Ok);
    end;

    procedure AssignInternalOfOtherExtensionInWith(var Other: Record "ERR TryExt Row"): Boolean
    var
        Ok: Boolean;
    begin
        with Other do
            Ok := TryInternalInput();
        exit(Ok);
    end;
}

table 94614 "ERR TryExt Modify Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 94615 "ERR TryExt Modify Row Ext" extends "ERR TryExt Modify Row"
{
    trigger OnBeforeModify()
    var
        Ok: Boolean;
    begin
        Ok := TryModify(xRec, false);
        if Ok then
            Input := -1;
    end;

    [TryFunction]
    local procedure TryModify(var Row: Record "ERR TryExt Modify Row"; RunTrigger: Boolean)
    begin
        Row.Modify(RunTrigger);
    end;
}

page 94608 "ERR TryExt Card"
{
    PageType = Card;
    SourceTable = "ERR TryExt Row";

    layout
    {
        area(Content)
        {
            field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
            field(PageWrite; WriteNow)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    WriteNow := TryModifyRow(xRec, false);
                end;
            }
        }
    }

    var
        WriteNow: Boolean;

    [TryFunction]
    local procedure TryModifyRow(var Row: Record "ERR TryExt Row"; RunTrigger: Boolean)
    begin
        Row.Modify(RunTrigger);
    end;
}

pageextension 94609 "ERR TryExt Card Ext" extends "ERR TryExt Card"
{
    layout
    {
        addlast(Content)
        {
            field(OpenResult; OpenOk) { ApplicationArea = All; }
            field(TryInput; TryValue)
            {
                ApplicationArea = All;

                trigger OnValidate()
                var
                    Ok: Boolean;
                begin
                    Ok := TryPage(TryValue);
                    ValidateOk := Ok;
                    LastText := CopyStr(GetLastErrorText(), 1, 100);
                end;
            }
            field(ValidateResult; ValidateOk) { ApplicationArea = All; }
            field(ErrorResult; LastText) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        OpenOk := TryPage(1);
    end;

    var
        OpenOk: Boolean;
        ValidateOk: Boolean;
        TryValue: Integer;
        LastText: Text[100];

    [TryFunction]
    local procedure TryPage(Value: Integer)
    begin
        if Value < 0 then
            Error('page extension %1', Value);
    end;
}

report 94610 "ERR TryExt Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "ERR TryExt Row") { }
    }
}

reportextension 94611 "ERR TryExt Report Ext" extends "ERR TryExt Report"
{
    trigger OnPreReport()
    var
        Holder: Codeunit "ERR TryExt Holder";
        Ok: Boolean;
    begin
        Ok := TryReport(1);
        Holder.Add(Format(Ok, 0, 9));
        Ok := TryReport(-1);
        Holder.Add(Format(Ok, 0, 9));
        Holder.Add(GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryReport(Value: Integer)
    begin
        if Value < 0 then
            Error('report extension %1', Value);
    end;
}

codeunit 94612 "ERR TryExt Holder"
{
    SingleInstance = true;

    var
        Values: Text;

    procedure Add(Value: Text)
    begin
        Values += Value + ';';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Values;
        Values := '';
    end;
}

codeunit 94604 "ERR TryExt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure TableExt_LocalTry_AssignedToLocalVariable_TrueAndFalse()
    // CLAIM: Ok := TryLocal(Value) in a table extension gives true, and false with the error text when it fails.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignLocalVariable(1), 'success');
        Assert.IsFalse(Row.AssignLocalVariable(-1), 'failure');
        Assert.AreEqual('table extension -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_LocalTry_AssignedToGlobalVariable_TrueAndFalse()
    // CLAIM: the target may be a global variable of the table extension.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignGlobalVariable(1), 'success');
        Assert.IsFalse(Row.AssignGlobalVariable(-1), 'failure');
    end;

    [Test]
    procedure TableExt_LocalTry_AssignedToNamedReturnValue_TrueAndFalse()
    // CLAIM: the target may be the named return value of a procedure of the table extension.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignReturnValue(1), 'success');
        Assert.IsFalse(Row.AssignReturnValue(-1), 'failure');
    end;

    [Test]
    procedure TableExt_LocalTryWithoutParameters_Assigned_False()
    // CLAIM: a local try function without parameters gives false when it fails.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsFalse(Row.AssignNoArguments(), 'failure');
        Assert.AreEqual('no arguments', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_InternalTry_Assigned_TrueAndFalse()
    // CLAIM: an internal try function of the table extension gives its result to a Boolean.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignInternal(1), 'success');
        Assert.IsFalse(Row.AssignInternal(-1), 'failure');
        Assert.AreEqual('internal -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_PublicTry_Assigned_TrueAndFalse()
    // CLAIM: a public try function of the table extension gives its result to a Boolean.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignPublic(1), 'success');
        Assert.IsFalse(Row.AssignPublic(-1), 'failure');
        Assert.AreEqual('public -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_TryOfBaseTable_Assigned_TrueAndFalse()
    // CLAIM: a table extension assigns the result of a public try function of the base table.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignBase(1), 'success');
        Assert.IsFalse(Row.AssignBase(-1), 'failure');
        Assert.AreEqual('base -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_TryOfOtherExtension_Assigned_TrueAndFalse()
    // CLAIM: a table extension assigns the result of a public try function of another extension of the same table.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignOfOtherExtension(1), 'success');
        Assert.IsFalse(Row.AssignOfOtherExtension(-1), 'failure');
        Assert.AreEqual('public -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_ProtectedTry_Assigned_TrueAndFalse()
    // CLAIM: a protected try function of the table extension gives its result to a Boolean.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignProtected(1), 'success');
        Assert.IsFalse(Row.AssignProtected(-1), 'failure');
        Assert.AreEqual('protected -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_ProtectedTryOfOtherExtension_Assigned_TrueAndFalse()
    // CLAIM: a table extension assigns the result of a protected try function of another extension of the same table and app.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignProtectedOfOtherExtension(1), 'success');
        Assert.IsFalse(Row.AssignProtectedOfOtherExtension(-1), 'failure');
        Assert.AreEqual('protected -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_InternalTryOfOtherExtension_Assigned_TrueAndFalse()
    // CLAIM: a table extension assigns the result of an internal try function of another extension of the same table and app.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignInternalOfOtherExtension(1), 'success');
        Assert.IsFalse(Row.AssignInternalOfOtherExtension(-1), 'failure');
        Assert.AreEqual('internal -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_ProtectedTry_AssignedInWith_UsesTheWithRecord()
    // CLAIM: in a with statement the assigned protected try function runs on the record of the statement.
    var
        Row: Record "ERR TryExt Row";
        Other: Record "ERR TryExt Row";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := 1;

        Assert.IsTrue(Row.AssignProtectedInWith(Other), 'success');
        Other.Input := -1;
        Assert.IsFalse(Row.AssignProtectedInWith(Other), 'failure');
        Assert.AreEqual('protected input -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_RestrictedTryOfOtherExtension_AssignedInWith_UsesTheWithRecord()
    // CLAIM: the same for a protected and an internal try function of another extension.
    var
        Row: Record "ERR TryExt Row";
        Other: Record "ERR TryExt Row";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := 1;

        Assert.IsTrue(Row.AssignProtectedOfOtherExtensionInWith(Other), 'protected success');
        Assert.IsTrue(Row.AssignInternalOfOtherExtensionInWith(Other), 'internal success');
        Other.Input := -1;
        Assert.IsFalse(Row.AssignProtectedOfOtherExtensionInWith(Other), 'protected failure');
        Assert.AreEqual('protected input -1', GetLastErrorText(), 'protected text');
        Assert.IsFalse(Row.AssignInternalOfOtherExtensionInWith(Other), 'internal failure');
        Assert.AreEqual('internal input -1', GetLastErrorText(), 'internal text');
    end;

    [Test]
    procedure TableExt_OverloadedLocalTry_Assigned_ArgumentPicksOverload()
    // CLAIM: with two local try functions of one name, the argument picks the one whose result is assigned.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Assert.IsTrue(Row.AssignOverloadText('good'), 'text success');
        Assert.IsFalse(Row.AssignOverloadText('bad'), 'text failure');
        Assert.AreEqual('overload text bad', GetLastErrorText(), 'text of the Text overload');
        Assert.IsTrue(Row.AssignOverloadInteger(1), 'integer success');
        Assert.IsFalse(Row.AssignOverloadInteger(-1), 'integer failure');
        Assert.AreEqual('overload integer -1', GetLastErrorText(), 'text of the Integer overload');
    end;

    [Test]
    procedure TableExt_LocalTryWithVarParameter_Assigned_KeepsChangedValue()
    // CLAIM: a var parameter keeps the value the try function gave it, also when it fails after that.
    var
        Row: Record "ERR TryExt Row";
        Changed: Integer;
    begin
        Initialize();

        Assert.IsTrue(Row.AssignVarArgument(5, Changed), 'success');
        Assert.AreEqual(5, Changed, 'value after success');
        Assert.IsFalse(Row.AssignVarArgument(-6, Changed), 'failure');
        Assert.AreEqual(-6, Changed, 'value after failure');
    end;

    [Test]
    procedure TableExt_LocalTry_AssignedInFieldTrigger_TrueAndFalse()
    // CLAIM: OnValidate of a field of the table extension assigns the result of a local try function.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        Row.Validate("Ext Input", 1);
        Assert.IsTrue(Row."Ext Result", 'success');
        Row.Validate("Ext Input", -1);
        Assert.IsFalse(Row."Ext Result", 'failure');
        Assert.AreEqual('table extension -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_LocalTry_AssignedToFieldInInsertTrigger_TrueAndFalse()
    // CLAIM: OnBeforeInsert of the table extension assigns the result of a local try function to a field of Rec.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        AddRow(Row, 1, 1);
        Row.Get(1);
        Assert.IsTrue(Row."Insert Result", 'success');
        AddRow(Row, 2, -1);
        Row.Get(2);
        Assert.IsFalse(Row."Insert Result", 'failure');
        Assert.AreEqual('table extension -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_LocalTryModifiesXRec_AssignedInFieldTrigger_Throws()
    // CLAIM: a write to xRec inside a local try function whose result is assigned in OnValidate stops with TryFunctionWrite.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        AddRow(Row, 1, 1);
        asserterror Row.Validate("Ext Write", true);
        Assert.AreEqual('TryFunctionWrite', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure TableExt_LocalTryModifiesXRec_AssignedInModifyTrigger_Throws()
    // CLAIM: the same write in OnBeforeModify of the table extension stops with TryFunctionWrite too.
    var
        Row: Record "ERR TryExt Modify Row";
    begin
        Initialize();

        Row."Entry No." := 1;
        Row.Insert();
        Row.Input := 5;
        asserterror Row.Modify(true);
        Assert.AreEqual('TryFunctionWrite', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure Table_LocalTryModifiesXRec_AssignedInFieldTrigger_Throws()
    // CLAIM: in the table itself the same write to xRec stops with TryFunctionWrite.
    var
        Row: Record "ERR TryExt Row";
    begin
        Initialize();

        AddRow(Row, 1, 1);
        asserterror Row.Validate("Base Write", true);
        Assert.AreEqual('TryFunctionWrite', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure Page_LocalTryModifiesXRec_AssignedInControlTrigger_Throws()
    // CLAIM: in a page the same write to xRec stops SetValue; the text names the refused MODIFY.
    var
        Row: Record "ERR TryExt Row";
        Card: TestPage "ERR TryExt Card";
    begin
        Initialize();
        AddRow(Row, 1, 1);

        Card.OpenEdit();
        asserterror Card.PageWrite.SetValue(true);
        Assert.AreNotEqual(0, StrPos(GetLastErrorText(), 'Call to the function ''MODIFY'' is not allowed inside the call to'), GetLastErrorText());
    end;

    [Test]
    procedure PageExt_LocalTry_AssignedInTriggers_TrueAndFalse()
    // CLAIM: OnOpenPage and a control's OnValidate of a page extension assign the result of its local try function.
    var
        Row: Record "ERR TryExt Row";
        Card: TestPage "ERR TryExt Card";
    begin
        Initialize();
        AddRow(Row, 1, 1);

        Card.OpenEdit();
        Assert.AreEqual('Yes', Card.OpenResult.Value(), 'open');
        Card.TryInput.SetValue(5);
        Assert.AreEqual('Yes', Card.ValidateResult.Value(), 'success');
        Card.TryInput.SetValue(-1);
        Assert.AreEqual('No', Card.ValidateResult.Value(), 'failure');
        Assert.AreEqual('page extension -1', Card.ErrorResult.Value(), 'text');
        Card.Close();
    end;

    [Test]
    procedure ReportExt_LocalTry_AssignedInPreReport_TrueAndFalse()
    // CLAIM: OnPreReport of a report extension assigns the result of its local try function.
    var
        Holder: Codeunit "ERR TryExt Holder";
        Taken: Text;
    begin
        Initialize();
        Taken := Holder.Take();

        Report.Run(Report::"ERR TryExt Report", false);
        Taken := Holder.Take();
        Assert.AreEqual('true;false;report extension -1;', Taken, 'results');
    end;

    [Test]
    procedure TableExt_LocalTry_AssignedInWith_UsesTheCurrentRecord()
    // CLAIM: a local try function is not visible through the record of a with statement over the same table, so the call runs on the current record.
    var
        Row: Record "ERR TryWith Row";
        Other: Record "ERR TryWith Row";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Assert.AreEqual('true:;', Row.AssignLocal(Other), 'the with record is negative');

        Row.Input := -1;
        Other.Input := 2;
        Assert.AreEqual('false:row local -1;', Row.AssignLocal(Other), 'the current record is negative');
    end;

    [Test]
    procedure TableExt_LocalTry_ConditionInWith_UsesTheCurrentRecord()
    // CLAIM: the same when the call is the condition of an if statement.
    var
        Row: Record "ERR TryWith Row";
        Other: Record "ERR TryWith Row";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Assert.AreEqual('true:;', Row.ConditionLocal(Other), 'the with record is negative');

        Row.Input := -1;
        Other.Input := 2;
        Assert.AreEqual('false:row local -1;', Row.ConditionLocal(Other), 'the current record is negative');
    end;

    [Test]
    procedure TableExt_LocalTry_StatementInWith_UsesTheCurrentRecord()
    // CLAIM: the same when the result is not used: the error of the current record is raised, not one of the with record.
    var
        Row: Record "ERR TryWith Row";
        Other: Record "ERR TryWith Row";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Row.StatementLocal(Other);

        Row.Input := -1;
        Other.Input := 2;
        asserterror Row.StatementLocal(Other);
        Assert.AreEqual('row local -1', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure TableExt_TryOfBaseTable_AssignedInWith_UsesTheWithRecord()
    // CLAIM: an internal, a protected and a public try function of the extended table run on the record of the with statement.
    var
        Row: Record "ERR TryWith Row";
        Other: Record "ERR TryWith Row";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Assert.AreEqual('false:table internal -2;false:table protected -2;false:table public -2;', Row.AssignOfTable(Other), 'the with record is negative');

        Row.Input := -1;
        Other.Input := 2;
        Assert.AreEqual('true:;true:;true:;', Row.AssignOfTable(Other), 'the current record is negative');
    end;

    [Test]
    procedure TableExt_SameNameTry_AssignedInWithOfOtherTable_AccessPicksTheFunction()
    // CLAIM: both tables have an extension with the function. An internal and a public one of the with record run on it; a local and a protected one are not visible there, so the function of the calling extension runs on the current record.
    var
        Row: Record "ERR TryWith Row";
        Other: Record "ERR TryWith Other";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Assert.AreEqual('true:;false:other internal -2;true:;false:other public -2;', Row.AssignSameName(Other), 'the with record is negative');

        Row.Input := -1;
        Other.Input := 2;
        Assert.AreEqual('false:row local -1;true:;false:row protected -1;true:;', Row.AssignSameName(Other), 'the current record is negative');
    end;

    [Test]
    procedure TableExt_SameNameTry_ConditionInWithOfOtherTable_AccessPicksTheFunction()
    // CLAIM: the same when the call is the condition of an if statement.
    var
        Row: Record "ERR TryWith Row";
        Other: Record "ERR TryWith Other";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Assert.AreEqual('true:;false:other internal -2;true:;false:other public -2;', Row.ConditionSameName(Other), 'the with record is negative');

        Row.Input := -1;
        Other.Input := 2;
        Assert.AreEqual('false:row local -1;true:;false:row protected -1;true:;', Row.ConditionSameName(Other), 'the current record is negative');
    end;

    [Test]
    procedure TableExt_TryOfOtherTable_AssignedInWith_UsesTheWithRecord()
    // CLAIM: an internal and a public try function that only the extension of the other table has run on the record of the with statement.
    var
        Row: Record "ERR TryWith Row";
        Other: Record "ERR TryWith Other";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Assert.AreEqual('false:other only internal -2;false:other only public -2;', Row.AssignOnlyInOther(Other), 'the with record is negative');

        Row.Input := -1;
        Other.Input := 2;
        Assert.AreEqual('true:;true:;', Row.AssignOnlyInOther(Other), 'the current record is negative');
    end;

    [Test]
    procedure TableExt_TryOfExtensionInOtherApp_AssignedInWith_UsesTheWithRecord()
    // CLAIM: an internal (the app allows it), a protected and a public try function of an extension in another app run on the record of the with statement.
    var
        Row: Record "ERR TryFx Row";
        Other: Record "ERR TryFx Row";
    begin
        Initialize();
        Row.Input := 1;
        Other.Input := -2;
        Assert.AreEqual('false:fixture internal -2;false:fixture protected -2;false:fixture public -2;', Row.AssignOfOtherAppInWith(Other), 'the with record is negative');

        Row.Input := -1;
        Other.Input := 2;
        Assert.AreEqual('true:;true:;true:;', Row.AssignOfOtherAppInWith(Other), 'the current record is negative');
    end;

    [Test]
    procedure TableExt_TryOfExtensionInOtherApp_Assigned_TrueAndFalse()
    // CLAIM: the result of an internal (the app allows it), a protected and a public try function of an extension in another app.
    var
        Row: Record "ERR TryFx Row";
    begin
        Initialize();
        Row.Input := 1;
        Assert.AreEqual('true:;true:;true:;', Row.AssignOfOtherApp(), 'success');

        Row.Input := -1;
        Assert.AreEqual('false:fixture internal -1;false:fixture protected -1;false:fixture public -1;', Row.AssignOfOtherApp(), 'failure');
    end;

    local procedure AddRow(var Row: Record "ERR TryExt Row"; EntryNo: Integer; Input: Integer)
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row.Input := Input;
        Row.Insert(true);
    end;

    local procedure Initialize()
    var
        Row: Record "ERR TryExt Row";
        ModifyRow: Record "ERR TryExt Modify Row";
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
        ModifyRow.DeleteAll();
    end;
}

// The record of a with statement: which function the name binds, and on which record it runs.
table 94616 "ERR TryWith Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    [TryFunction]
    internal procedure TryInternalOfTable()
    begin
        if Input < 0 then
            Error('table internal %1', Input);
    end;

    [TryFunction]
    protected procedure TryProtectedOfTable()
    begin
        if Input < 0 then
            Error('table protected %1', Input);
    end;

    [TryFunction]
    procedure TryPublicOfTable()
    begin
        if Input < 0 then
            Error('table public %1', Input);
    end;
}

tableextension 94617 "ERR TryWith Row Ext" extends "ERR TryWith Row"
{
    procedure AssignLocal(var Other: Record "ERR TryWith Row"): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        with Other do
            Ok := TryLocal();
        Log += Result(Ok);
        exit(Log);
    end;

    procedure ConditionLocal(var Other: Record "ERR TryWith Row"): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        Ok := false;
        with Other do
            if TryLocal() then
                Ok := true;
        Log += Result(Ok);
        exit(Log);
    end;

    procedure StatementLocal(var Other: Record "ERR TryWith Row")
    begin
        with Other do
            TryLocal();
    end;

    procedure AssignOfTable(var Other: Record "ERR TryWith Row"): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        with Other do
            Ok := TryInternalOfTable();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TryProtectedOfTable();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TryPublicOfTable();
        Log += Result(Ok);
        exit(Log);
    end;

    procedure AssignSameName(var Other: Record "ERR TryWith Other"): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        with Other do
            Ok := TrySameLocal();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TrySameInternal();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TrySameProtected();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TrySamePublic();
        Log += Result(Ok);
        exit(Log);
    end;

    procedure ConditionSameName(var Other: Record "ERR TryWith Other"): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        Ok := false;
        with Other do
            if TrySameLocal() then
                Ok := true;
        Log += Result(Ok);
        ClearLastError();
        Ok := false;
        with Other do
            if TrySameInternal() then
                Ok := true;
        Log += Result(Ok);
        ClearLastError();
        Ok := false;
        with Other do
            if TrySameProtected() then
                Ok := true;
        Log += Result(Ok);
        ClearLastError();
        Ok := false;
        with Other do
            if TrySamePublic() then
                Ok := true;
        Log += Result(Ok);
        exit(Log);
    end;

    procedure AssignOnlyInOther(var Other: Record "ERR TryWith Other"): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        with Other do
            Ok := TryOnlyInternal();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TryOnlyPublic();
        Log += Result(Ok);
        exit(Log);
    end;

    local procedure Result(Ok: Boolean): Text
    begin
        exit(StrSubstNo('%1:%2;', Format(Ok, 0, 9), GetLastErrorText()));
    end;

    [TryFunction]
    local procedure TryLocal()
    begin
        if Input < 0 then
            Error('row local %1', Input);
    end;

    [TryFunction]
    local procedure TrySameLocal()
    begin
        if Input < 0 then
            Error('row local %1', Input);
    end;

    [TryFunction]
    procedure TrySameInternal()
    begin
        if Input < 0 then
            Error('row internal %1', Input);
    end;

    [TryFunction]
    procedure TrySameProtected()
    begin
        if Input < 0 then
            Error('row protected %1', Input);
    end;

    [TryFunction]
    procedure TrySamePublic()
    begin
        if Input < 0 then
            Error('row public %1', Input);
    end;
}

table 94618 "ERR TryWith Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Input; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 94619 "ERR TryWith Other Ext" extends "ERR TryWith Other"
{
    [TryFunction]
    local procedure TrySameLocal()
    begin
        if Input < 0 then
            Error('other local %1', Input);
    end;

    [TryFunction]
    internal procedure TrySameInternal()
    begin
        if Input < 0 then
            Error('other internal %1', Input);
    end;

    [TryFunction]
    protected procedure TrySameProtected()
    begin
        if Input < 0 then
            Error('other protected %1', Input);
    end;

    [TryFunction]
    procedure TrySamePublic()
    begin
        if Input < 0 then
            Error('other public %1', Input);
    end;

    [TryFunction]
    internal procedure TryOnlyInternal()
    begin
        if Input < 0 then
            Error('other only internal %1', Input);
    end;

    [TryFunction]
    procedure TryOnlyPublic()
    begin
        if Input < 0 then
            Error('other only public %1', Input);
    end;
}

// The table and the extension that declares the functions are in another app, the AL Internals Test Fixture.
tableextension 94620 "ERR TryFx Caller Ext" extends "ERR TryFx Row"
{
    procedure AssignOfOtherApp(): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        Ok := TryFixtureInternal();
        Log += Result(Ok);
        ClearLastError();
        Ok := TryFixtureProtected();
        Log += Result(Ok);
        ClearLastError();
        Ok := TryFixturePublic();
        Log += Result(Ok);
        exit(Log);
    end;

    procedure AssignOfOtherAppInWith(var Other: Record "ERR TryFx Row"): Text
    var
        Ok: Boolean;
        Log: Text;
    begin
        ClearLastError();
        with Other do
            Ok := TryFixtureInternal();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TryFixtureProtected();
        Log += Result(Ok);
        ClearLastError();
        with Other do
            Ok := TryFixturePublic();
        Log += Result(Ok);
        exit(Log);
    end;

    local procedure Result(Ok: Boolean): Text
    begin
        exit(StrSubstNo('%1:%2;', Format(Ok, 0, 9), GetLastErrorText()));
    end;
}
