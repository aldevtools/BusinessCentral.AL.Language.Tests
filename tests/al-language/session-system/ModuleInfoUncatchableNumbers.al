// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-next-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// A session StartSession started takes a number with NumberSequence.Next and then fails, by the error of a member read after a
// failed NavApp.GetModuleInfo (see ModuleInfoUncatchable.al) or by Error. In every cell the number stays taken and the rows the
// session wrote since its last Commit are gone: with and without a Commit before the write, one and two Next calls, with no
// Record and with a Record handed over. StartSession in a test needs TestIsolation Disabled; BC 27 refuses it (the #else branch).
// Object ids: codeunits 97900 to 97908, 97911 to 97915, 97920, 97921, 97923.
// BC versions: 27, 28, 29

codeunit 97900 "LT MIU Num N01R"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N01R-W');
        if NumberSequence.Next('LTMIU-N01R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97901 "LT MIU Num N01E"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N01E-W');
        if NumberSequence.Next('LTMIU-N01E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97902 "LT MIU Num N02R"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N02R-W');
        if NumberSequence.Next('LTMIU-N02R') = 0 then;
        if NumberSequence.Next('LTMIU-N02R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97903 "LT MIU Num N02E"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N02E-W');
        if NumberSequence.Next('LTMIU-N02E') = 0 then;
        if NumberSequence.Next('LTMIU-N02E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97904 "LT MIU Num N11R"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N11R-K');
        Commit();
        Writes.Add('N11R-W');
        if NumberSequence.Next('LTMIU-N11R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97905 "LT MIU Num N11E"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N11E-K');
        Commit();
        Writes.Add('N11E-W');
        if NumberSequence.Next('LTMIU-N11E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97906 "LT MIU Num N12R"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N12R-K');
        Commit();
        Writes.Add('N12R-W');
        if NumberSequence.Next('LTMIU-N12R') = 0 then;
        if NumberSequence.Next('LTMIU-N12R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97907 "LT MIU Num N12E"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N12E-K');
        Commit();
        Writes.Add('N12E-W');
        if NumberSequence.Next('LTMIU-N12E') = 0 then;
        if NumberSequence.Next('LTMIU-N12E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97908 "LT MIU Num R01R"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R01R-W');
        if NumberSequence.Next('LTMIU-R01R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97911 "LT MIU Num R01E"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R01E-W');
        if NumberSequence.Next('LTMIU-R01E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97912 "LT MIU Num R02R"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R02R-W');
        if NumberSequence.Next('LTMIU-R02R') = 0 then;
        if NumberSequence.Next('LTMIU-R02R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97913 "LT MIU Num R02E"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R02E-W');
        if NumberSequence.Next('LTMIU-R02E') = 0 then;
        if NumberSequence.Next('LTMIU-R02E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97914 "LT MIU Num R11R"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R11R-K');
        Commit();
        Writes.Add('R11R-W');
        if NumberSequence.Next('LTMIU-R11R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97915 "LT MIU Num R11E"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R11E-K');
        Commit();
        Writes.Add('R11E-W');
        if NumberSequence.Next('LTMIU-R11E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97920 "LT MIU Num R12R"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R12R-K');
        Commit();
        Writes.Add('R12R-W');
        if NumberSequence.Next('LTMIU-R12R') = 0 then;
        if NumberSequence.Next('LTMIU-R12R') = 0 then;
        Writes.FailedRead();
    end;
}

codeunit 97921 "LT MIU Num R12E"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('R12E-K');
        Commit();
        Writes.Add('R12E-W');
        if NumberSequence.Next('LTMIU-R12E') = 0 then;
        if NumberSequence.Next('LTMIU-R12E') = 0 then;
        Error('plain x');
    end;
}

codeunit 97923 "LT MIU Number Sequence Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure NoRecord_OneNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N01R", 'N01R', false, 'No', '2');
    end;

    [Test]
    procedure NoRecord_OneNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N01E", 'N01E', false, 'No', '2');
    end;

    [Test]
    procedure NoRecord_TwoNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N02R", 'N02R', false, 'No', '3');
    end;

    [Test]
    procedure NoRecord_TwoNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N02E", 'N02E', false, 'No', '3');
    end;

    [Test]
    procedure NoRecord_CommitFirst_OneNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N11R", 'N11R', false, 'Yes', '2');
    end;

    [Test]
    procedure NoRecord_CommitFirst_OneNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N11E", 'N11E', false, 'Yes', '2');
    end;

    [Test]
    procedure NoRecord_CommitFirst_TwoNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N12R", 'N12R', false, 'Yes', '3');
    end;

    [Test]
    procedure NoRecord_CommitFirst_TwoNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num N12E", 'N12E', false, 'Yes', '3');
    end;

    [Test]
    procedure WithRecord_OneNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R01R", 'R01R', true, 'No', '2');
    end;

    [Test]
    procedure WithRecord_OneNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R01E", 'R01E', true, 'No', '2');
    end;

    [Test]
    procedure WithRecord_TwoNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R02R", 'R02R', true, 'No', '3');
    end;

    [Test]
    procedure WithRecord_TwoNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R02E", 'R02E', true, 'No', '3');
    end;

    [Test]
    procedure WithRecord_CommitFirst_OneNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R11R", 'R11R', true, 'Yes', '2');
    end;

    [Test]
    procedure WithRecord_CommitFirst_OneNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R11E", 'R11E', true, 'Yes', '2');
    end;

    [Test]
    procedure WithRecord_CommitFirst_TwoNext_NullReference_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R12R", 'R12R', true, 'Yes', '3');
    end;

    [Test]
    procedure WithRecord_CommitFirst_TwoNext_Error_NumberStaysTaken()
    begin
        Check(Codeunit::"LT MIU Num R12E", 'R12E', true, 'Yes', '3');
    end;

    local procedure Check(CodeunitId: Integer; Cell: Code[10]; WithRecord: Boolean; CommittedRow: Text; NextNumber: Text)
    var
        Row: Record "LT MIU Row";
        Writes: Codeunit "LT MIU Writes";
        Observer: Codeunit "Probe Observer";
        SequenceName: Text;
        SessionId: Integer;
        Tries: Integer;
        Started: Boolean;
    begin
        SequenceName := 'LTMIU-' + Cell;
        Row.DeleteAll();
        if NumberSequence.Exists(SequenceName) then
            NumberSequence.Delete(SequenceName);
        NumberSequence.Insert(SequenceName, 1, 1);
        Commit();

        ClearLastError();
        Row."Code" := Cell;
        if WithRecord then
            Started := TryStartWithRow(SessionId, CodeunitId, Row)
        else
            Started := TryStart(SessionId, CodeunitId);
        Observer.Observe('start_ok', Format(Started));
        Observer.ObserveError('start');
        if Started then begin
            while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
                Sleep(100);
                Tries += 1;
            end;
            SelectLatestVersion();
            Observer.Observe('session_ended', Format(not Session.IsSessionActive(SessionId)));
            Observer.Observe('committed_row', Writes.Has(Cell + '-K'));
            Observer.Observe('uncommitted_row', Writes.Has(Cell + '-W'));
            Observer.Observe('next', Format(NumberSequence.Next(SequenceName)));
        end;
#if BC28PLUS
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('start|text', '');
        Observer.Expect('start|code', '');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('committed_row', CommittedRow);
        Observer.Expect('uncommitted_row', 'No');
        Observer.Expect('next', NextNumber);
#else
        Observer.Expect('start_ok', 'No');
        Observer.Expect('start|text', 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryStart(var SessionId: Integer; CodeunitId: Integer)
    begin
        Session.StartSession(SessionId, CodeunitId);
    end;

    [TryFunction]
    local procedure TryStartWithRow(var SessionId: Integer; CodeunitId: Integer; var Row: Record "LT MIU Row")
    begin
        Session.StartSession(SessionId, CodeunitId, CompanyName(), Row);
    end;
}
