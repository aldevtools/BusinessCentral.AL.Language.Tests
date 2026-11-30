// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testrunner-codeunits
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-installation-codeunit
// Scope: in-scope
// Fixtures for TriInstallTests.al (al-runner issues 6924 and 9793): install code runs a test runner codeunit (Subtype = TestRunner) or a test
//   codeunit (Subtype = Test). The install codeunit "LT TRI Install" runs one cell after the other and stores what each cell saw in
//   "LT TRI Trace". The tests read those rows in the test session.
// local object: the cells run at install time, so the facts are written by install code and read later by a test.
// Install code must never fail (check-install-triggers.py lists "LT TRI Install"): every cell that can raise runs behind
//   `if Codeunit.Run(...)` after a Commit(); the cells without an outer guard were seen not to raise on BC 27.5, 28.5 and 29.0.
//   Every write is `if Insert() then;` into a DataPerCompany = false table.
// The subject test codeunits do nothing unless the SingleInstance "LT TRI Context" is active, and only "LT TRI Install" activates it.
//   So in a normal test run they pass and write nothing; the message handler test calls Message so its handler runs.
// singleinstance-shared-on-purpose: "LT TRI Context" is the trace of one install session; the two subject test codeunits only read
//   its flags, which stay at their defaults in every test session.
// BC versions: 27 - 29

table 76550 "LT TRI Trace"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Company; Text[30]) { }
        field(2; Cell; Code[10]) { }
        field(3; Trace; Text[2048]) { }
        field(4; "Run Ok"; Text[10]) { }
        field(5; "Error Text"; Text[2048]) { }
        field(6; "Error Code"; Text[250]) { }
        field(7; Effects; Text[2048]) { }
    }

    keys { key(PK; Company, Cell) { Clustered = true; } }
}

table 76551 "LT TRI Effect"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Company; Text[30]) { }
        field(2; Cell; Code[10]) { }
        field(3; Name; Text[100]) { }
    }

    keys { key(PK; Company, Cell, Name) { Clustered = true; } }
}

codeunit 76552 "LT TRI Context"
{
    SingleInstance = true;

    var
        Active: Boolean;
        CurrentCell: Code[10];
        CurrentCompany: Text[30];
        BeforeMode: Integer;
        RunMode: Integer;
        FailOn: Boolean;
        Lines: Text;

    // BeforeMode: 0 = OnBeforeTestRun returns true, 1 = false for every call, 2 = true only for the OnRun call (FunctionName '').
    // RunMode: 0 = runner OnRun runs "LT TRI Subject", 1 = the same as Ok := Codeunit.Run(..), 2 = runs "LT TRI Subject Msg".
    procedure Start(Cell: Code[10]; Company: Text[30]; NewBeforeMode: Integer; NewRunMode: Integer; NewFailOn: Boolean)
    begin
        Active := true;
        CurrentCell := Cell;
        CurrentCompany := Company;
        BeforeMode := NewBeforeMode;
        RunMode := NewRunMode;
        FailOn := NewFailOn;
        Lines := '';
    end;

    procedure Stop()
    begin
        Active := false;
    end;

    procedure IsActive(): Boolean
    begin
        exit(Active);
    end;

    procedure Cell(): Code[10]
    begin
        exit(CurrentCell);
    end;

    procedure Company(): Text[30]
    begin
        exit(CurrentCompany);
    end;

    procedure GetBeforeMode(): Integer
    begin
        exit(BeforeMode);
    end;

    procedure GetRunMode(): Integer
    begin
        exit(RunMode);
    end;

    procedure GetFailOn(): Boolean
    begin
        exit(FailOn);
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Joined(): Text
    begin
        exit(Lines);
    end;
}

codeunit 76553 "LT TRI Hook"
{
    procedure SubjectOnRun(SubjectName: Text)
    var
        Context: Codeunit "LT TRI Context";
    begin
        if not Context.IsActive() then
            exit;
        Context.Add(SubjectName + ' OnRun ctx=' + Format(Session.GetExecutionContext()));
    end;

    procedure Method(Name: Text; CanFail: Boolean)
    var
        Context: Codeunit "LT TRI Context";
    begin
        if not Context.IsActive() then
            exit;
        Context.Add('method ' + Name);
        WriteEffect('m:' + Name);
        if CanFail and Context.GetFailOn() then
            Error('LT TRI method failed on purpose');
    end;

    procedure Note(Line: Text)
    var
        Context: Codeunit "LT TRI Context";
    begin
        if Context.IsActive() then
            Context.Add(Line);
    end;

    procedure WriteEffect(Name: Text)
    var
        Context: Codeunit "LT TRI Context";
        Effect: Record "LT TRI Effect";
    begin
        Effect.Init();
        Effect.Company := Context.Company();
        Effect.Cell := Context.Cell();
        Effect.Name := CopyStr(Name, 1, MaxStrLen(Effect.Name));
        if Effect.Insert() then;
    end;
}

codeunit 76554 "LT TRI Subject"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    var
        Hook: Codeunit "LT TRI Hook";
    begin
        Hook.SubjectOnRun('subject');
    end;

    [Test]
    procedure TriSubject_Passes_NoError()
    var
        Hook: Codeunit "LT TRI Hook";
    begin
        Hook.Method('Passes', false);
    end;

    [Test]
    procedure TriSubject_FailsWhenAsked_NoErrorOtherwise()
    var
        Hook: Codeunit "LT TRI Hook";
    begin
        Hook.Method('Fails', true);
    end;
}

codeunit 76555 "LT TRI Subject Msg"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    var
        Hook: Codeunit "LT TRI Hook";
    begin
        Hook.SubjectOnRun('subject msg');
    end;

    [Test]
    [HandlerFunctions('TriMessageHandler')]
    procedure TriSubjectMsg_Message_Handled()
    var
        Hook: Codeunit "LT TRI Hook";
    begin
        Hook.Method('Message', false);
        Message('LT TRI message');
        Hook.Note('after message');
    end;

    [MessageHandler]
    procedure TriMessageHandler(Msg: Text[1024])
    var
        Hook: Codeunit "LT TRI Hook";
    begin
        Hook.Note('handler ' + Msg);
    end;
}

codeunit 76556 "LT TRI Runner Body"
{
    procedure RunnerOnRun(RunnerName: Text)
    var
        Context: Codeunit "LT TRI Context";
        Ok: Boolean;
    begin
        Context.Add(RunnerName + ' OnRun');
        case Context.GetRunMode() of
            0:
                Codeunit.Run(Codeunit::"LT TRI Subject");
            1:
                begin
                    ClearLastError();
                    Ok := Codeunit.Run(Codeunit::"LT TRI Subject");
                    Context.Add('guarded ok=' + Format(Ok) + ' err=' + GetLastErrorText());
                end;
            2:
                Codeunit.Run(Codeunit::"LT TRI Subject Msg");
        end;
        Context.Add(RunnerName + ' OnRun end');
    end;

    procedure Before(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text): Boolean
    var
        Context: Codeunit "LT TRI Context";
        Hook: Codeunit "LT TRI Hook";
        Result: Boolean;
    begin
        case Context.GetBeforeMode() of
            0:
                Result := true;
            1:
                Result := false;
            2:
                Result := FunctionName = '';
        end;
        Context.Add(StrSubstNo('before %1 %2 [%3] -> %4', CodeunitId, CodeunitName, FunctionName, Result));
        Hook.WriteEffect('b:' + FunctionName);
        exit(Result);
    end;

    procedure After(CodeunitId: Integer; FunctionName: Text; IsSuccess: Boolean)
    var
        Context: Codeunit "LT TRI Context";
    begin
        if IsSuccess then
            Context.Add(StrSubstNo('after %1 [%2] %3', CodeunitId, FunctionName, IsSuccess))
        else
            Context.Add(StrSubstNo('after %1 [%2] %3 err=%4', CodeunitId, FunctionName, IsSuccess, GetLastErrorText()));
    end;
}

codeunit 76557 "LT TRI Runner"
{
    Subtype = TestRunner;
    TestIsolation = Disabled;

    trigger OnRun()
    var
        Body: Codeunit "LT TRI Runner Body";
    begin
        Body.RunnerOnRun('runner');
    end;

    trigger OnBeforeTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; FunctionTestPermissions: TestPermissions): Boolean
    var
        Body: Codeunit "LT TRI Runner Body";
    begin
        exit(Body.Before(CodeunitId, CodeunitName, FunctionName));
    end;

    trigger OnAfterTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; FunctionTestPermissions: TestPermissions; IsSuccess: Boolean)
    var
        Body: Codeunit "LT TRI Runner Body";
    begin
        Body.After(CodeunitId, FunctionName, IsSuccess);
    end;
}

codeunit 76558 "LT TRI Runner Isol"
{
    Subtype = TestRunner;
    TestIsolation = Codeunit;

    trigger OnRun()
    var
        Body: Codeunit "LT TRI Runner Body";
    begin
        Body.RunnerOnRun('runner isol');
    end;

    trigger OnBeforeTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; FunctionTestPermissions: TestPermissions): Boolean
    var
        Body: Codeunit "LT TRI Runner Body";
    begin
        exit(Body.Before(CodeunitId, CodeunitName, FunctionName));
    end;

    trigger OnAfterTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; FunctionTestPermissions: TestPermissions; IsSuccess: Boolean)
    var
        Body: Codeunit "LT TRI Runner Body";
    begin
        Body.After(CodeunitId, FunctionName, IsSuccess);
    end;
}

// The outer guard of the cells that can raise: install code runs it with `if Codeunit.Run(..)` after a Commit().
codeunit 76559 "LT TRI Cell Run"
{
    trigger OnRun()
    var
        Context: Codeunit "LT TRI Context";
        Hook: Codeunit "LT TRI Hook";
    begin
        case Context.Cell() of
            'C5':
                Codeunit.Run(Codeunit::"LT TRI Subject");
            'C6':
                begin
                    Hook.WriteEffect('pre-insert');
                    if Codeunit.Run(Codeunit::"LT TRI Runner") then
                        Context.Add('inner run true')
                    else
                        Context.Add('inner run false err=' + GetLastErrorText());
                end;
            'C10', 'C10F':
                Codeunit.Run(Codeunit::"LT TRI Runner Isol");
            else
                Codeunit.Run(Codeunit::"LT TRI Runner");
        end;
        Context.Add('cell run end');
    end;
}

codeunit 76560 "LT TRI Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Company: Text[30];
    begin
        Company := CopyStr(CompanyName(), 1, 30);
        Guarded('C1', Company, 0, 0, false);
        Guarded('C2', Company, 1, 0, false);
        Guarded('C2B', Company, 2, 0, false);
        Guarded('C4', Company, 0, 0, true);
        Guarded('C5', Company, 0, 0, true);
        Guarded('C6', Company, 0, 0, false);
        Guarded('C7', Company, 0, 1, true);
        Guarded('C8', Company, 0, 2, false);
        Guarded('C10', Company, 0, 0, false);
        Guarded('C10F', Company, 0, 0, true);
    end;

    trigger OnInstallAppPerDatabase()
    begin
        Guarded('C3', '#DB', 0, 0, false);
    end;

    local procedure Guarded(Cell: Code[10]; Company: Text[30]; BeforeMode: Integer; RunMode: Integer; FailOn: Boolean)
    var
        Context: Codeunit "LT TRI Context";
        Ok: Boolean;
    begin
        Commit();
        Context.Start(Cell, Company, BeforeMode, RunMode, FailOn);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT TRI Cell Run");
        Context.Add('install after run');
        Store(Format(Ok), GetLastErrorText(), GetLastErrorCode());
    end;

    local procedure Store(RunOk: Text; ErrorText: Text; ErrorCode: Text)
    var
        Context: Codeunit "LT TRI Context";
        Trace: Record "LT TRI Trace";
        Effect: Record "LT TRI Effect";
        Effects: Text;
    begin
        Context.Stop();
        Effect.SetRange(Company, Context.Company());
        Effect.SetRange(Cell, Context.Cell());
        if Effect.FindSet() then
            repeat
                Effects += Effect.Name + ';';
            until Effect.Next() = 0;
        Trace.Init();
        Trace.Company := Context.Company();
        Trace.Cell := Context.Cell();
        Trace.Trace := CopyStr(Context.Joined(), 1, MaxStrLen(Trace.Trace));
        Trace."Run Ok" := CopyStr(RunOk, 1, MaxStrLen(Trace."Run Ok"));
        Trace."Error Text" := CopyStr(ErrorText, 1, MaxStrLen(Trace."Error Text"));
        Trace."Error Code" := CopyStr(ErrorCode, 1, MaxStrLen(Trace."Error Code"));
        Trace.Effects := CopyStr(Effects, 1, MaxStrLen(Trace.Effects));
        if Trace.Insert() then;
    end;
}
