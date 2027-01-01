// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); local objects 89380-89392 (reasons on each object)
// Probe: Error(<global Text or Code variable>) and what GetLastErrorText(true), GetLastErrorText(false) and GetLastErrorCode return.
// Facts: GetLastErrorText(true) (ExcludeCustomerContent), GetLastErrorText(false) and GetLastErrorCode for Error(<global Text variable>)
//   of a codeunit, a SingleInstance codeunit, a table (OnInsert, OnModify and OnDelete triggers, a procedure), a page trigger
//   (OnOpenPage) and an event subscriber: caught by a TryFunction whose result is used, by a TryFunction called as a statement under an
//   outer asserterror, by a direct asserterror, by asserterror of a procedure call, and by Codeunit.Run with a Boolean result; with no,
//   one, two, three, five (Integer, Text, Decimal, Date, Boolean) and ten substitution arguments; a bounded Text[20] global; a global
//   assigned by an earlier call (also through a used TryFunction); a global never assigned (empty text); a global Code variable.
//   The pinned base shape is in SnLastErrorTextMoreForms.al (ErrorOfGlobalFieldCallAndLocalLabel_ExcludeFlag, `global`).
//   Transfers into the raise: a table field's OnValidate through Validate, a page procedure, a page's OnAfterGetRecord through
//   TestPage.OpenView, a direct asserterror in the test codeunit, a library raise, a table OnRename trigger, DeleteAll with an
//   OnDelete trigger and a library raise inside an xmlport's OnPreXmlPort through Xmlport.Export give the flag text. Different: a page
//   action through TestPage.Invoke and a page field through TestPage.SetValue (wrapped text and code TestWrapped:Dialog or
//   TestValidation), a page OnNewRecord through TestPage.OpenNew (code Dialog:TargetInvocation).
//   The substituted values (Date, Decimal, Boolean) are formatted in the en-US session language.
// Not measured: Error(<global Text>) raised in a report trigger, a query, a control add-in; ModifyAll with a raising OnModify trigger.
// BC versions: 27, 28, 29 (same values on all three)

// local object: the OnInsert, OnModify and OnDelete triggers and a procedure raise Error(<global Text>), which is the shape under test.
table 89380 "LT GTE Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }

    var
        TrigMsg: Text;

    trigger OnInsert()
    begin
        TrigMsg := 'Trigger global message';
        Error(TrigMsg);
    end;

    trigger OnModify()
    begin
        TrigMsg := 'Modify trigger message';
        Error(TrigMsg);
    end;

    trigger OnDelete()
    begin
        TrigMsg := 'Delete trigger message';
        Error(TrigMsg);
    end;

    procedure RaiseInProcedure()
    begin
        TrigMsg := 'Table procedure message';
        Error(TrigMsg);
    end;
}

// local object: the OnOpenPage trigger raises Error(<global Text>), which is the shape under test.
page 89385 "LT GTE Card"
{
    PageType = Card;
    SourceTable = "LT GTE Row";

    layout { area(Content) { field(Name; Rec.Name) { } } }

    var
        PageMsg: Text;

    trigger OnOpenPage()
    begin
        PageMsg := 'Page trigger message';
        Error(PageMsg);
    end;
}

// local object: the event subscriber raises Error(<global Text>), which is the shape under test.
codeunit 89386 "LT GTE Subscriber"
{
    EventSubscriberInstance = StaticAutomatic;

    var
        SubMsg: Text;

    [EventSubscriber(ObjectType::Table, Database::"LT GTE Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure RaiseOnRename()
    begin
        SubMsg := 'Subscriber message';
        Error(SubMsg);
    end;
}

// local object: its procedures raise Error(<global Text or Code variable>) from a codeunit with global variables, which is the shape under test.
codeunit 89381 "LT GTE Lib"
{
    var
        GlobalMsg: Text;
        BoundMsg: Text[20];
        Code20: Code[20];

    procedure SetUnbounded()
    begin
        GlobalMsg := 'Retained message';
    end;

    procedure RaiseNoAssign()
    begin
        Error(GlobalMsg);
    end;

    procedure RaiseAssign()
    begin
        GlobalMsg := 'Assigned message';
        Error(GlobalMsg);
    end;

    procedure RaiseAssignOneArg()
    begin
        GlobalMsg := 'Failed %1';
        Error(GlobalMsg, 7);
    end;

    procedure RaiseAssignTwoArgs()
    begin
        GlobalMsg := 'Failed %1 and %2';
        Error(GlobalMsg, 7, 'x');
    end;

    procedure RaiseAssignZeroArgsPercent()
    begin
        GlobalMsg := 'Failed %1';
        Error(GlobalMsg);
    end;

    procedure RaiseBounded()
    begin
        BoundMsg := 'Bounded message';
        Error(BoundMsg);
    end;

    procedure RaiseBoundedArg()
    begin
        BoundMsg := 'Bounded %1';
        Error(BoundMsg, 5);
    end;

    procedure RaiseAssignThreeArgs()
    begin
        GlobalMsg := 'Failed %1 and %2 and %3';
        Error(GlobalMsg, 7, 'x', 9);
    end;

    procedure RaiseAssignFiveMixedArgs()
    begin
        GlobalMsg := 'F %1 %2 %3 %4 %5';
        Error(GlobalMsg, 7, 'x', 1.5, 20261231D, true);
    end;

    procedure RaiseAssignTenArgs()
    begin
        GlobalMsg := 'T %1 %2 %3 %4 %5 %6 %7 %8 %9 %10';
        Error(GlobalMsg, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
    end;

    [TryFunction]
    procedure TryNoAssign()
    begin
        Error(GlobalMsg);
    end;

    procedure RaiseCode()
    begin
        Code20 := 'CODEVAL';
        Error(Code20);
    end;

    procedure DirectAsserterror(): Text
    begin
        GlobalMsg := 'Direct message';
        asserterror Error(GlobalMsg);
        exit(GetLastErrorText(true) + '|' + GetLastErrorText(false) + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    procedure TryAssign()
    begin
        GlobalMsg := 'Try message';
        Error(GlobalMsg);
    end;

    [TryFunction]
    procedure TryOneArg()
    begin
        RaiseAssignOneArg();
    end;
}

// local object: a SingleInstance codeunit keeps its global Text across calls, which is the shape under test.
codeunit 89382 "LT GTE Single"
{
    SingleInstance = true;

    var
        GlobalMsg: Text;

    procedure SetUnbounded()
    begin
        GlobalMsg := 'Single retained';
    end;

    procedure RaiseNoAssign()
    begin
        Error(GlobalMsg);
    end;

    procedure RaiseAssign()
    begin
        GlobalMsg := 'Single assigned';
        Error(GlobalMsg);
    end;
}

// local object: runs a raising procedure through Codeunit.Run, which is the shape under test.
codeunit 89383 "LT GTE Runner"
{
    var
        GlobalMsg: Text;

    trigger OnRun()
    begin
        GlobalMsg := 'Run message';
        Error(GlobalMsg);
    end;
}


// local object: the field OnValidate, OnDelete and OnRename triggers raise Error(<global Text>), which is the shape under test.
table 89387 "LT GTE Row2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[50])
        {
            trigger OnValidate()
            begin
                FieldMsg := 'Table field message';
                Error(FieldMsg);
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }

    var
        FieldMsg: Text;

    trigger OnDelete()
    begin
        FieldMsg := 'Table delete message';
        Error(FieldMsg);
    end;

    trigger OnRename()
    begin
        FieldMsg := 'Table rename message';
        Error(FieldMsg);
    end;
}

// local object: a plain table that holds the rows the TestPage cells open.
table 89388 "LT GTE Plain"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: its action, field validation and procedure raise Error(<global Text>), which is the shape under test.
page 89389 "LT GTE Sites Card"
{
    PageType = Card;
    SourceTable = "LT GTE Plain";

    layout
    {
        area(Content)
        {
            field(Name; Rec.Name)
            {
                trigger OnValidate()
                begin
                    PageMsg := 'Page field message';
                    Error(PageMsg);
                end;
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Boom)
            {
                trigger OnAction()
                begin
                    PageMsg := 'Page action message';
                    Error(PageMsg);
                end;
            }
        }
    }

    var
        PageMsg: Text;

    procedure RaiseInPageProc()
    begin
        PageMsg := 'Page procedure message';
        Error(PageMsg);
    end;
}

// local object: the OnAfterGetRecord trigger raises Error(<global Text>), which is the shape under test.
page 89390 "LT GTE Sites AfterGet"
{
    PageType = Card;
    SourceTable = "LT GTE Plain";

    layout { area(Content) { field(Name; Rec.Name) { } } }

    var
        PageMsg: Text;

    trigger OnAfterGetRecord()
    begin
        PageMsg := 'After get record message';
        Error(PageMsg);
    end;
}

// local object: the OnNewRecord trigger raises Error(<global Text>), which is the shape under test.
page 89391 "LT GTE Sites New"
{
    PageType = Card;
    SourceTable = "LT GTE Plain";

    layout { area(Content) { field(Name; Rec.Name) { } } }

    var
        PageMsg: Text;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        PageMsg := 'New record message';
        Error(PageMsg);
    end;
}

// local object: the OnPreXmlPort trigger raises through a library codeunit, which is the shape under test.
xmlport 89392 "LT GTE Sites Xmlport"
{
    Direction = Export;
    schema { textelement(Root) { } }

    trigger OnPreXmlPort()
    var
        Lib: Codeunit "LT GTE Lib";
    begin
        Lib.RaiseAssign();
    end;
}

codeunit 89384 "LT GTE Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        TestGlobal: Text;

    local procedure Initialize()
    var
        Row: Record "LT GTE Row";
        Row2: Record "LT GTE Row2";
        Plain: Record "LT GTE Plain";
    begin
        Row.DeleteAll();
        Row2.DeleteAll();
        Plain.DeleteAll();
        Commit();
    end;

    local procedure Forms(Name: Text; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Name + '_true', GetLastErrorText(true));
        Observer.Observe(Name + '_false', GetLastErrorText(false));
        Observer.Observe(Name + '_code', GetLastErrorCode());
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryTestGlobal()
    begin
        TestGlobal := 'Test global message';
        Error(TestGlobal);
    end;

    [Test]
    procedure TestCodeunitGlobal_TryUsed_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ClearLastError();
        if not TryTestGlobal() then Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Test global message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TestCodeunitGlobal_DirectAsserterror_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ClearLastError();
        TestGlobal := 'Direct test global';
        asserterror Error(TestGlobal);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Direct test global');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LibraryGlobal_DirectAsserterrorInLibrary_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
        Direct: Text;
    begin
        Initialize();
        ClearLastError();
        Direct := Lib.DirectAsserterror();
        Observer.Observe('c_true', Direct);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details|Direct message|Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LibraryGlobal_AsserterrorOfCall_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseAssign();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Assigned message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LibraryGlobal_TryUsed_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        if not Lib.TryAssign() then Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Try message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure LibraryGlobal_CodeunitRunBoolean_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ClearLastError();
        if not Codeunit.Run(Codeunit::"LT GTE Runner") then Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Run message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure OneSubstitutionArgument_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseAssignOneArg();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Failed 7');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TwoSubstitutionArguments_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseAssignTwoArgs();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Failed 7 and x');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PercentTemplateWithoutArguments_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseAssignZeroArgsPercent();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Failed %1');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure OneSubstitutionArgument_TryUsed_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        if not Lib.TryOneArg() then Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Failed 7');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure BoundedText_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseBounded();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Bounded message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure BoundedText_OneArgument_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseBoundedArg();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Bounded 5');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure RetainedFromEarlierCall_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        Lib.SetUnbounded();
        asserterror Lib.RaiseNoAssign();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Retained message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure NeverAssigned_Empty_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseNoAssign();
        Forms('c', Observer);
        Observer.Expect('c_true', '');
        Observer.Expect('c_false', '');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure SingleInstance_Assigned_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Single: Codeunit "LT GTE Single";
    begin
        Initialize();
        ClearLastError();
        asserterror Single.RaiseAssign();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Single assigned');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure SingleInstance_Retained_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Single: Codeunit "LT GTE Single";
    begin
        Initialize();
        ClearLastError();
        Single.SetUnbounded();
        asserterror Single.RaiseNoAssign();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Single retained');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TableTriggerGlobal_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 1;
        asserterror Row.Insert(true);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Trigger global message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure GlobalCode_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseCode();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'CODEVAL');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure DiscardedTryFunction_OuterAsserterror_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.TryAssign();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Try message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TryUsed_RetainedGlobal_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        Lib.SetUnbounded();
        if not Lib.TryNoAssign() then Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Retained message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeSubstitutionArguments_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseAssignThreeArgs();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Failed 7 and x and 9');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure FiveMixedOperandTypes_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseAssignFiveMixedArgs();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'F 7 x 1.5 12/31/26 Yes');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TenSubstitutionArguments_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Lib: Codeunit "LT GTE Lib";
    begin
        Initialize();
        ClearLastError();
        asserterror Lib.RaiseAssignTenArgs();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'T 1 2 3 4 5 6 7 8 9 10');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TableOnModifyTrigger_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 2;
        Row.Insert(false);
        asserterror Row.Modify(true);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Modify trigger message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TableOnDeleteTrigger_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 3;
        Row.Insert(false);
        asserterror Row.Delete(true);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Delete trigger message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TableProcedure_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row";
    begin
        Initialize();
        ClearLastError();
        asserterror Row.RaiseInProcedure();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Table procedure message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PageOnOpenPageTrigger_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT GTE Card";
    begin
        Initialize();
        ClearLastError();
        asserterror Card.OpenView();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Page trigger message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure EventSubscriber_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 4;
        Row.Insert(false);
        asserterror Row.Rename(5);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Subscriber message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PageActionInvoke_NotTheFlag()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT GTE Sites Card";
        Row: Record "LT GTE Plain";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Card.OpenView();
        asserterror Card.Boom.Invoke();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('c_false', 'Page action message');
        Observer.Expect('c_code', 'TestWrapped:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PageFieldValidateSetValue_NotTheFlag()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT GTE Sites Card";
        Row: Record "LT GTE Plain";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Card.OpenEdit();
        asserterror Card.Name.SetValue('x');
        Forms('c', Observer);
        Observer.Expect('c_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('c_false', 'Validation error for Field: Name,  Message = ''Page field message (Select Refresh to discard errors)''');
        Observer.Expect('c_code', 'TestValidation');
        Observer.Verify();
    end;

    [Test]
    procedure TableFieldValidate_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row2";
    begin
        Initialize();
        ClearLastError();
        asserterror Row.Validate(Name, 'x');
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Table field message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PageProcedure_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Card: Page "LT GTE Sites Card";
    begin
        Initialize();
        ClearLastError();
        asserterror Card.RaiseInPageProc();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Page procedure message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PageOnAfterGetRecordOpenView_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT GTE Sites AfterGet";
        Row: Record "LT GTE Plain";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        asserterror Card.OpenView();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'After get record message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure PageOnNewRecordOpenNew_OtherCode()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT GTE Sites New";
    begin
        Initialize();
        ClearLastError();
        asserterror Card.OpenNew();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'New record message');
        Observer.Expect('c_code', 'Dialog:TargetInvocation');
        Observer.Verify();
    end;

    [Test]
    procedure TableOnRenameTrigger_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row2";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        asserterror Row.Rename(2);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Table rename message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure XmlportExportLibraryRaise_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();
        ClearLastError();
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        asserterror Xmlport.Export(Xmlport::"LT GTE Sites Xmlport", OutS);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Assigned message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure TableDeleteAll_ExcludeFlag()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT GTE Row2";
    begin
        Initialize();
        ClearLastError();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        asserterror Row.DeleteAll(true);
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'Table delete message');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;
}
