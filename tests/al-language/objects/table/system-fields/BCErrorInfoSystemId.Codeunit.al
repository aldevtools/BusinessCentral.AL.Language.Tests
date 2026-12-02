// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/errorinfo/errorinfo-systemid-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table BC Enum Row (80953, types/lt-bc-enum-variant/BcEnumObjects.al)
// Corpus issue 659 item 6 (from al-runtime-rs #255): the method form ErrorInfo.SystemId(Guid) / SystemId(), its value on a new ErrorInfo,
// after ErrorInfo.Create with a record, after Clear and copy, and on the ErrorInfo returned by GetCollectedErrors after a collectible Error(ErrorInfo).
// The property form (ErrInfo.SystemId := ...) is in errorinfo/lt-errnotif/EnTErrorInfoProps.al.

codeunit 80985 "BC ErrorInfo SystemId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fixed(): Guid
    var
        G: Guid;
    begin
        Evaluate(G, '{6A2F1C3E-0000-4000-8000-000000000001}');
        exit(G);
    end;

    [Test]
    procedure SystemId_Method_RoundTrip_Repro()
    var
        Info: ErrorInfo;
        Value: Guid;
    begin
        // The repro of al-runtime-rs #255.
        Value := CreateGuid();
        Info := ErrorInfo.Create('Repro');
        Info.SystemId(Value);
        if Info.SystemId() <> Value then
            Error('The error SystemId did not round-trip.');
    end;

    [Test]
    procedure SystemId_Method_DefaultsAndValues()
    var
        Observer: Codeunit "Probe Observer";
        Info: ErrorInfo;
        Copy: ErrorInfo;
        Empty: Guid;
    begin
        Observer.Observe('fresh var', Format(Info.SystemId()));
        Info := ErrorInfo.Create('x');
        Observer.Observe('after create', Format(Info.SystemId()));
        Info.SystemId(Fixed());
        Observer.Observe('after set', Format(Info.SystemId()));
        Observer.Observe('property reads same', Format(Info.SystemId = Fixed()));
        Observer.Observe('tableid after set', Format(Info.TableId()));
        Observer.Observe('recordid after set', Format(Info.RecordId()));
        Copy := Info;
        Copy.SystemId(Empty);
        Observer.Observe('copy cleared', Format(Copy.SystemId()));
        Observer.Observe('original after copy cleared', Format(Info.SystemId()));
        Clear(Info);
        Observer.Observe('after clear', Format(Info.SystemId()));
        Observer.Expect('fresh var', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('after create', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('after set', '{6A2F1C3E-0000-4000-8000-000000000001}');
        Observer.Expect('property reads same', 'Yes');
        Observer.Expect('tableid after set', '0');
        Observer.Expect('recordid after set', '');
        Observer.Expect('copy cleared', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('original after copy cleared', '{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('after clear', '{00000000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;

    [Test]
    procedure SystemId_From_Create_With_Record()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BC Enum Row";
        Info: ErrorInfo;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Info := ErrorInfo.Create('x', false, Row);
        Observer.Observe('create record sysid equal', Format(Info.SystemId() = Row.SystemId));
        Observer.Observe('create record tableid', Format(Info.TableId()));
        Observer.Observe('create record recordid', Format(Info.RecordId() = Row.RecordId));
        Info := ErrorInfo.Create('x', false, Row, Row.FieldNo(Kind));
        Observer.Observe('create record field sysid equal', Format(Info.SystemId() = Row.SystemId));
        Observer.Observe('create record field fieldno', Format(Info.FieldNo()));
        Info := ErrorInfo.Create('x');
        Info.RecordId(Row.RecordId);
        Observer.Observe('recordid setter sets sysid', Format(Info.SystemId() = Row.SystemId));
        Observer.Observe('recordid setter sysid null', Format(IsNullGuid(Info.SystemId())));
        Row.DeleteAll();
        Observer.Expect('create record sysid equal', 'Yes');
        Observer.Expect('create record tableid', '80953');
        Observer.Expect('create record recordid', 'Yes');
        Observer.Expect('create record field sysid equal', 'Yes');
        Observer.Expect('create record field fieldno', '2');
        Observer.Expect('recordid setter sets sysid', 'No');
        Observer.Expect('recordid setter sysid null', 'Yes');
        Observer.Verify();
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure RaiseCollectible(Id: Guid)
    var
        Info: ErrorInfo;
    begin
        Info := ErrorInfo.Create('bc collected');
        Info.Collectible(true);
        Info.SystemId(Id);
        Error(Info);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectAndRead(var Observer: Codeunit "Probe Observer")
    var
        Errors: List of [ErrorInfo];
        Info: ErrorInfo;
    begin
        RaiseCollectible(Fixed());
        Errors := GetCollectedErrors(true);
        Observer.Observe('collected count', Format(Errors.Count()));
        if Errors.Count() > 0 then begin
            Info := Errors.Get(1);
            Observer.Observe('collected message', Info.Message());
            Observer.Observe('collected sysid', Format(Info.SystemId()));
        end;
    end;

    [Test]
    procedure SystemId_On_CollectedError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CollectAndRead(Observer);
        Observer.Expect('collected count', '1');
        Observer.Expect('collected message', 'bc collected');
        Observer.Expect('collected sysid', '{6A2F1C3E-0000-4000-8000-000000000001}');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRaise(Id: Guid)
    var
        Info: ErrorInfo;
    begin
        Info := ErrorInfo.Create('bc raised');
        Info.SystemId(Id);
        Error(Info);
    end;

    [Test]
    procedure SystemId_ErrorRaised_InTryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        Observer.Observe('try result', Format(TryRaise(Fixed())));
        Observer.ObserveError('last error');
        asserterror TryRaise(Fixed());
        Observer.ObserveError('asserterror');
        Observer.Expect('try result', 'No');
        Observer.Expect('last error|text', 'bc raised');
        Observer.Expect('last error|code', 'Dialog');
        Observer.Expect('asserterror|text', 'bc raised');
        Observer.Expect('asserterror|code', 'Dialog');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "W4 RecRef Get Row";
    begin
        R.DeleteAll();
        R.Id := 1;
        R.Info := 'one';
        R.Insert();
    end;

    // Writer Y30 (2026-10-31, measured on SaaS BC 29 and the CI legs 27.5/28.5/29.0): RecordRef.SystemIdNo answers 2000000000 on
    // a RecordRef that is not open (never opened, after Close, after Clear) and raises no error. RecordRef.Get(RecordId) on a
    // RecordRef that is not open opens the RecordId's table and loads the row when it exists; when the row is missing the ref
    // stays closed (Number 0, IsEmpty raises "The record is not open."). On an open ref a missing row leaves it open.
    [TryFunction]
    local procedure Y30TrySystemIdNo(var RR: RecordRef; var No: Integer)
    begin
        No := RR.SystemIdNo();
    end;

    local procedure Y30SystemIdNo(var RR: RecordRef): Text
    var
        No: Integer;
    begin
        ClearLastError();
        if Y30TrySystemIdNo(RR, No) then
            exit('ok ' + Format(No));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Y30_SystemIdNo_NotOpen()
    var
        RR: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('never_opened', Y30SystemIdNo(RR));
        RR.Open(Database::"W4 RecRef Get Row");
        Observer.Observe('open', Y30SystemIdNo(RR));
        RR.Close();
        Observer.Observe('after_close', Y30SystemIdNo(RR));
        Observer.Observe('after_close_number', Format(RR.Number()));
        RR.Open(Database::"W4 RecRef Get Row");
        Clear(RR);
        Observer.Observe('after_clear', Y30SystemIdNo(RR));
        Observer.Expect('never_opened', 'ok 2000000000');
        Observer.Expect('open', 'ok 2000000000');
        Observer.Expect('after_close', 'ok 2000000000');
        Observer.Expect('after_close_number', '0');
        Observer.Expect('after_clear', 'ok 2000000000');
        Observer.Verify();
    end;

    local procedure Start()
    var
        Cust: Record Customer;
    begin
        Cust.SetFilter("No.", 'XRM*');
        Cust.DeleteAll(false);
        Log.Reset();
        Log.SetSubs(true);
    end;

    local procedure NewCust(var Cust: Record Customer; No: Code[20]; Name: Text[100])
    begin
        Cust.Init();
        Cust."No." := No;
        Cust.Name := Name;
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    [Test]
    procedure Insert_True_Customer_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        Log.SetMode('sid');
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l2', 'E.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM1/A/XRM1 x=XRM1/A/ xs0=Yes');
        Observer.Expect('l4', 'E.I r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l5', 'E.AI r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l6', 'S.AI r=XRM1/A/XRM1 rt=Yes rp=XRM1/A/');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT XRM Cust Log";
}
