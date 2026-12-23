// Split from W4RecordRefGetUnopened.al (corpus restructure): the tests of this file that belong to objects/table/system-fields.

codeunit 50123 "W4 RecRef Get Tests Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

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
}
