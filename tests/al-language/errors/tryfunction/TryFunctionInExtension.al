// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-tryfunction-attribute
// Scope: in-scope (Cloud-compatible)
// Area: the result of a [TryFunction] that a table extension, page extension or report extension declares, assigned to a
//   Boolean, and of one with an xRec argument in a table and a page: the declaring object, the caller (trigger, procedure, another extension), the target, the kind of procedure.
// Not here: a target that is no Boolean does not compile (must-not-compile 6223).
// local object: the extension objects that declare the try functions are under test
// Fixtures used: Assert, ALTFixtureCleanup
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
