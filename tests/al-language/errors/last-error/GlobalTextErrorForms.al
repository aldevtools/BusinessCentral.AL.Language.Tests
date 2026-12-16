// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 89380-89384
// Probe: runtime PR 10880 (Error of a global Text variable). Values asserted are what a local BC 29.0 run produced (standalone app, 2026-12-16).
// Facts: GetLastErrorText(true) (ExcludeCustomerContent), GetLastErrorText(false) and GetLastErrorCode for Error(<global Text variable>) of
//   a codeunit, a SingleInstance codeunit and a table trigger: caught by a TryFunction whose result is used, by a direct asserterror, by
//   asserterror of a procedure call, and by Codeunit.Run with a Boolean result; with no, one and two substitution arguments; a bounded
//   Text[20] global; a global assigned by an earlier call; a global never assigned (empty text); a global Code variable.
//   A TryFunction called as a statement lets the error pass on to its caller (not asserted here). The pinned base shape is in
//   SnLastErrorTextMoreForms.al (ErrorOfGlobalFieldCallAndLocalLabel_ExcludeFlag, `global`).
// BC versions: 29 (27 and 28 by CI)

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
}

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


codeunit 89384 "LT GTE Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        TestGlobal: Text;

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
        Lib: Codeunit "LT GTE Lib";
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Lib: Codeunit "LT GTE Lib";
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Lib: Codeunit "LT GTE Lib";
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Lib: Codeunit "LT GTE Lib";
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Lib: Codeunit "LT GTE Lib";
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Lib: Codeunit "LT GTE Lib";
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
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
        Single: Codeunit "LT GTE Single";
        Row: Record "LT GTE Row";
    begin
        ClearLastError();
        asserterror Lib.RaiseCode();
        Forms('c', Observer);
        Observer.Expect('c_true', 'Use ERROR with a text constant to improve telemetry details');
        Observer.Expect('c_false', 'CODEVAL');
        Observer.Expect('c_code', 'Dialog');
        Observer.Verify();
    end;
}
