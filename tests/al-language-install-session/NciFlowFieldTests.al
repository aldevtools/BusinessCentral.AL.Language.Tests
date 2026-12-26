// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-flowfields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT NCF Line, LT NCF Global Line, LT NCF Head, LT NCF Read, LT NCF Subs
//   (NciFlowField.al).
// Question: what per-database install code (no company chosen) reads with FlowFields, CalcFields and CountApprox.
// Measured on BC 28.5 (standalone app with the same reads): a record that names a company calculates FlowFields over that
//   company's rows. A record that names none raises "You must choose a company before you can access the "<caption>"
//   table." with the caption of the FlowField's source table for CalcFields, and answers a FlowField over a
//   DataPerCompany = false table. A Microsoft table without a Caption names itself in the text.
// Not asserted: numbers of rows of Microsoft tables (only "0 or not"), 'No. Series' rows of the last company, the error
//   code (DB:Ok was measured).
// Also measured on BC 28.5: a sort by a FlowField orders by the named company's values, and a sorted read returns the row
//   with the sort FlowField filled and the others 0. With no company, a compared FlowField of the record is calculated first.
//   A FlowField whose condition is on a FlowField of a DataPerCompany = false source table fails the install there (no AL
//   code catches it), so no test here can hold it.
// Not measured: CalcFields of a Blob with no company (it stops the install), DataPerCompany = false and temporary head
//   records, CalcSums, GetBySystemId, upgrade code.
// BC versions: 27 - 29
codeunit 79283 "LT NCF FlowField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Grp: Text; Cell: Text)
    var
        Log: Record "LT NCF Read";
    begin
        if Log.Get(Grp, Cell) then
            Observer.Observe(Cell, Log.Facts)
        else
            Observer.Observe(Cell, 'not read');
    end;

    [Test]
    procedure PerDatabase_HeadRecordNamesTheSessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'head first', 'CountApprox');
        ObserveCell(Observer, 'head first', 'CountApprox filtered');
        ObserveCell(Observer, 'head first', 'CountApprox no match');
        ObserveCell(Observer, 'head first', 'CountApprox FF app');
        ObserveCell(Observer, 'head first', 'Count');
        ObserveCell(Observer, 'head first', 'CalcFields app');
        ObserveCell(Observer, 'head first', 'CalcFields global');
        ObserveCell(Observer, 'head first', 'CalcFields 50');
        ObserveCell(Observer, 'head first', 'CalcFields 308');
        ObserveCell(Observer, 'head first', 'CalcFields blob');
        ObserveCell(Observer, 'head first', 'CalcFields none key');
        ObserveCell(Observer, 'head first', 'Count FF app');
        ObserveCell(Observer, 'head first', 'Count FF number');
        ObserveCell(Observer, 'head first', 'Count FF global');
        ObserveCell(Observer, 'head first', 'Count FF 50');
        ObserveCell(Observer, 'head first', 'Count FF 308');
        ObserveCell(Observer, 'head first', 'Count FF 50 no');
        ObserveCell(Observer, 'head first', 'IsEmpty FF app');
        ObserveCell(Observer, 'head first', 'IsEmpty FF 50');
        ObserveCell(Observer, 'head first', 'FindFirst FF app');
        ObserveCell(Observer, 'head first', 'FindFirst FF 50');
        ObserveCell(Observer, 'head first', 'FindSet FF app');
        ObserveCell(Observer, 'head first', 'FindSet FF global');
        ObserveCell(Observer, 'head first', 'FindSet FF 50');
        ObserveCell(Observer, 'head first', 'FindSet FF 308');
        ObserveCell(Observer, 'head first', 'FindSet auto app');
        ObserveCell(Observer, 'head first', 'FindSet auto global');
        ObserveCell(Observer, 'head first', 'FindSet auto 50');
        ObserveCell(Observer, 'head first', 'FindSet auto 308');
        ObserveCell(Observer, 'head first', 'Get auto app');
        ObserveCell(Observer, 'head first', 'Get auto 50');
        Observer.Expect('CountApprox', '2');
        Observer.Expect('CountApprox filtered', '1');
        Observer.Expect('CountApprox no match', '0');
        Observer.Expect('CountApprox FF app', '1');
        Observer.Expect('Count', '2');
        Observer.Expect('CalcFields app', '2 Yes 7 words A1 4');
        Observer.Expect('CalcFields global', '1');
        Observer.Expect('CalcFields 50', 'Yes Yes');
        Observer.Expect('CalcFields 308', 'Yes Yes');
        Observer.Expect('CalcFields blob', 'Yes');
        Observer.Expect('CalcFields none key', '0 No 0  0');
        Observer.Expect('Count FF app', '1');
        Observer.Expect('Count FF number', '1');
        Observer.Expect('Count FF global', '1');
        Observer.Expect('Count FF 50', '2');
        Observer.Expect('Count FF 308', '2');
        Observer.Expect('Count FF 50 no', '0');
        Observer.Expect('IsEmpty FF app', 'No');
        Observer.Expect('IsEmpty FF 50', 'No');
        Observer.Expect('FindFirst FF app', 'Yes A');
        Observer.Expect('FindFirst FF 50', 'Yes A');
        Observer.Expect('FindSet FF app', 'A: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF global', 'A: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF 50', 'A: 0 No 0  0 g0 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF 308', 'A: 0 No 0  0 g0 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet auto app', 'A: 2 Yes 7 words A1 4 g0 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet auto global', 'A: 0 No 0  0 g1 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet auto 50', 'A: 0 No 0  0 g0 pYes Yes sNo No; B: 0 No 0  0 g0 pYes Yes sNo No; ');
        Observer.Expect('FindSet auto 308', 'A: 0 No 0  0 g0 pNo No sYes Yes; B: 0 No 0  0 g0 pNo No sYes Yes; ');
        Observer.Expect('Get auto app', 'Yes 2');
        Observer.Expect('Get auto 50', 'Yes Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_HeadRecordNamesTheOtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'head last', 'CountApprox');
        ObserveCell(Observer, 'head last', 'CountApprox filtered');
        ObserveCell(Observer, 'head last', 'CountApprox no match');
        ObserveCell(Observer, 'head last', 'CountApprox FF app');
        ObserveCell(Observer, 'head last', 'Count');
        ObserveCell(Observer, 'head last', 'CalcFields app');
        ObserveCell(Observer, 'head last', 'CalcFields global');
        ObserveCell(Observer, 'head last', 'CalcFields 50');
        ObserveCell(Observer, 'head last', 'CalcFields blob');
        ObserveCell(Observer, 'head last', 'CalcFields none key');
        ObserveCell(Observer, 'head last', 'Count FF app');
        ObserveCell(Observer, 'head last', 'Count FF number');
        ObserveCell(Observer, 'head last', 'Count FF global');
        ObserveCell(Observer, 'head last', 'Count FF 50');
        ObserveCell(Observer, 'head last', 'Count FF 50 no');
        ObserveCell(Observer, 'head last', 'IsEmpty FF app');
        ObserveCell(Observer, 'head last', 'IsEmpty FF 50');
        ObserveCell(Observer, 'head last', 'FindFirst FF app');
        ObserveCell(Observer, 'head last', 'FindFirst FF 50');
        ObserveCell(Observer, 'head last', 'FindSet FF app');
        ObserveCell(Observer, 'head last', 'FindSet FF global');
        ObserveCell(Observer, 'head last', 'FindSet FF 50');
        ObserveCell(Observer, 'head last', 'FindSet auto app');
        ObserveCell(Observer, 'head last', 'FindSet auto global');
        ObserveCell(Observer, 'head last', 'FindSet auto 50');
        ObserveCell(Observer, 'head last', 'Get auto app');
        ObserveCell(Observer, 'head last', 'Get auto 50');
        Observer.Expect('CountApprox', '1');
        Observer.Expect('CountApprox filtered', '1');
        Observer.Expect('CountApprox no match', '0');
        Observer.Expect('CountApprox FF app', '1');
        Observer.Expect('Count', '1');
        Observer.Expect('CalcFields app', '3 Yes 18 words C1 7');
        Observer.Expect('CalcFields global', '4');
        Observer.Expect('CalcFields 50', 'No No');
        Observer.Expect('CalcFields blob', 'Yes');
        Observer.Expect('CalcFields none key', '0 No 0  0');
        Observer.Expect('Count FF app', '1');
        Observer.Expect('Count FF number', '1');
        Observer.Expect('Count FF global', '1');
        Observer.Expect('Count FF 50', '0');
        Observer.Expect('Count FF 50 no', '1');
        Observer.Expect('IsEmpty FF app', 'No');
        Observer.Expect('IsEmpty FF 50', 'Yes');
        Observer.Expect('FindFirst FF app', 'Yes C');
        Observer.Expect('FindFirst FF 50', 'No');
        Observer.Expect('FindSet FF app', 'C: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF global', 'C: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF 50', 'none');
        Observer.Expect('FindSet auto app', 'C: 3 Yes 18 words C1 7 g0 pNo No sNo No; ');
        Observer.Expect('FindSet auto global', 'C: 0 No 0  0 g4 pNo No sNo No; ');
        Observer.Expect('FindSet auto 50', 'C: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('Get auto app', 'Yes 3');
        Observer.Expect('Get auto 50', 'Yes No');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_HeadRecordNamesNoCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'head none', 'CountApprox');
        ObserveCell(Observer, 'head none', 'CountApprox filtered');
        ObserveCell(Observer, 'head none', 'CountApprox no match');
        ObserveCell(Observer, 'head none', 'CountApprox FF app');
        ObserveCell(Observer, 'head none', 'Count');
        ObserveCell(Observer, 'head none', 'CalcFields app');
        ObserveCell(Observer, 'head none', 'CalcFields global');
        ObserveCell(Observer, 'head none', 'CalcFields 50');
        ObserveCell(Observer, 'head none', 'CalcFields 308');
        ObserveCell(Observer, 'head none', 'CalcFields none key');
        ObserveCell(Observer, 'head none', 'Count FF app');
        ObserveCell(Observer, 'head none', 'Count FF number');
        ObserveCell(Observer, 'head none', 'Count FF global');
        ObserveCell(Observer, 'head none', 'Count FF 50');
        ObserveCell(Observer, 'head none', 'Count FF 308');
        ObserveCell(Observer, 'head none', 'Count FF 50 no');
        ObserveCell(Observer, 'head none', 'IsEmpty FF app');
        ObserveCell(Observer, 'head none', 'IsEmpty FF 50');
        Observer.Expect('CountApprox', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('CountApprox filtered', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('CountApprox no match', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('CountApprox FF app', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('Count', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('CalcFields app', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('CalcFields global', '1');
        Observer.Expect('CalcFields 50', 'error: You must choose a company before you can access the "Accounting Period" table.');
        Observer.Expect('CalcFields 308', 'error: You must choose a company before you can access the "No. Series" table.');
        Observer.Expect('CalcFields none key', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('Count FF app', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('Count FF number', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('Count FF global', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('Count FF 50', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('Count FF 308', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('Count FF 50 no', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('IsEmpty FF app', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('IsEmpty FF 50', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_RecordRefNamesTheSessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'ref first', 'CountApprox');
        ObserveCell(Observer, 'ref first', 'CalcField app');
        ObserveCell(Observer, 'ref first', 'CalcField 50');
        ObserveCell(Observer, 'ref first', 'Count FF app');
        ObserveCell(Observer, 'ref first', 'Count FF 50');
        ObserveCell(Observer, 'ref first', 'FindSet auto app');
        ObserveCell(Observer, 'ref first', 'FindSet auto 50');
        Observer.Expect('CountApprox', '2');
        Observer.Expect('CalcField app', '2');
        Observer.Expect('CalcField 50', 'Yes');
        Observer.Expect('Count FF app', '1');
        Observer.Expect('Count FF 50', '2');
        Observer.Expect('FindSet auto app', '2 0 ');
        Observer.Expect('FindSet auto 50', 'Yes Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_RecordRefNamesNoCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'ref none', 'CountApprox');
        ObserveCell(Observer, 'ref none', 'CalcField app');
        ObserveCell(Observer, 'ref none', 'CalcField 50');
        ObserveCell(Observer, 'ref none', 'Count FF app');
        ObserveCell(Observer, 'ref none', 'Count FF 50');
        ObserveCell(Observer, 'ref none', 'FindSet auto app');
        ObserveCell(Observer, 'ref none', 'FindSet auto 50');
        Observer.Expect('CountApprox', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('CalcField app', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('CalcField 50', 'error: You must choose a company before you can access the "Accounting Period" table.');
        Observer.Expect('Count FF app', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('Count FF 50', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('FindSet auto app', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Expect('FindSet auto 50', 'error: You must choose a company before you can access the "LT NCF Head" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_RetentionPolicySetup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '3901', 'open first IsEmpty');
        ObserveCell(Observer, '3901', 'open last IsEmpty');
        ObserveCell(Observer, '3901', 'change first IsEmpty');
        ObserveCell(Observer, '3901', 'none IsEmpty');
        ObserveCell(Observer, '3901', 'open first FindFirst');
        ObserveCell(Observer, '3901', 'open last FindFirst');
        ObserveCell(Observer, '3901', 'change first FindFirst');
        ObserveCell(Observer, '3901', 'none FindFirst');
        ObserveCell(Observer, '3901', 'open first Count is 0');
        ObserveCell(Observer, '3901', 'open last Count is 0');
        ObserveCell(Observer, '3901', 'change first Count is 0');
        ObserveCell(Observer, '3901', 'none Count');
        ObserveCell(Observer, '3901', 'open first CountApprox is 0');
        ObserveCell(Observer, '3901', 'open last CountApprox is 0');
        ObserveCell(Observer, '3901', 'change first CountApprox is 0');
        ObserveCell(Observer, '3901', 'none CountApprox');
        Observer.Expect('open first IsEmpty', 'No');
        Observer.Expect('open last IsEmpty', 'No');
        Observer.Expect('change first IsEmpty', 'No');
        Observer.Expect('none IsEmpty', 'error: You must choose a company before you can access the "Retention Policy Setup" table.');
        Observer.Expect('open first FindFirst', 'Yes');
        Observer.Expect('open last FindFirst', 'Yes');
        Observer.Expect('change first FindFirst', 'Yes');
        Observer.Expect('none FindFirst', 'error: You must choose a company before you can access the "Retention Policy Setup" table.');
        Observer.Expect('open first Count is 0', 'No');
        Observer.Expect('open last Count is 0', 'No');
        Observer.Expect('change first Count is 0', 'No');
        Observer.Expect('none Count', 'error: You must choose a company before you can access the "Retention Policy Setup" table.');
        Observer.Expect('open first CountApprox is 0', 'No');
        Observer.Expect('open last CountApprox is 0', 'No');
        Observer.Expect('change first CountApprox is 0', 'No');
        Observer.Expect('none CountApprox', 'error: You must choose a company before you can access the "Retention Policy Setup" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_EmailOutbox()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '8888', 'open first IsEmpty');
        ObserveCell(Observer, '8888', 'open last IsEmpty');
        ObserveCell(Observer, '8888', 'change first IsEmpty');
        ObserveCell(Observer, '8888', 'none IsEmpty');
        ObserveCell(Observer, '8888', 'open first FindFirst');
        ObserveCell(Observer, '8888', 'open last FindFirst');
        ObserveCell(Observer, '8888', 'change first FindFirst');
        ObserveCell(Observer, '8888', 'none FindFirst');
        ObserveCell(Observer, '8888', 'open first Count is 0');
        ObserveCell(Observer, '8888', 'open last Count is 0');
        ObserveCell(Observer, '8888', 'change first Count is 0');
        ObserveCell(Observer, '8888', 'none Count');
        ObserveCell(Observer, '8888', 'open first CountApprox is 0');
        ObserveCell(Observer, '8888', 'open last CountApprox is 0');
        ObserveCell(Observer, '8888', 'change first CountApprox is 0');
        ObserveCell(Observer, '8888', 'none CountApprox');
        Observer.Expect('open first IsEmpty', 'Yes');
        Observer.Expect('open last IsEmpty', 'Yes');
        Observer.Expect('change first IsEmpty', 'Yes');
        Observer.Expect('none IsEmpty', 'error: You must choose a company before you can access the "Email Outbox" table.');
        Observer.Expect('open first FindFirst', 'No');
        Observer.Expect('open last FindFirst', 'No');
        Observer.Expect('change first FindFirst', 'No');
        Observer.Expect('none FindFirst', 'error: You must choose a company before you can access the "Email Outbox" table.');
        Observer.Expect('open first Count is 0', 'Yes');
        Observer.Expect('open last Count is 0', 'Yes');
        Observer.Expect('change first Count is 0', 'Yes');
        Observer.Expect('none Count', 'error: You must choose a company before you can access the "Email Outbox" table.');
        Observer.Expect('open first CountApprox is 0', 'Yes');
        Observer.Expect('open last CountApprox is 0', 'Yes');
        Observer.Expect('change first CountApprox is 0', 'Yes');
        Observer.Expect('none CountApprox', 'error: You must choose a company before you can access the "Email Outbox" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_AccountingPeriod()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '50', 'open first IsEmpty');
        ObserveCell(Observer, '50', 'open last IsEmpty');
        ObserveCell(Observer, '50', 'change first IsEmpty');
        ObserveCell(Observer, '50', 'none IsEmpty');
        ObserveCell(Observer, '50', 'open first FindFirst');
        ObserveCell(Observer, '50', 'open last FindFirst');
        ObserveCell(Observer, '50', 'change first FindFirst');
        ObserveCell(Observer, '50', 'none FindFirst');
        ObserveCell(Observer, '50', 'open first Count is 0');
        ObserveCell(Observer, '50', 'open last Count is 0');
        ObserveCell(Observer, '50', 'change first Count is 0');
        ObserveCell(Observer, '50', 'none Count');
        ObserveCell(Observer, '50', 'open first CountApprox is 0');
        ObserveCell(Observer, '50', 'open last CountApprox is 0');
        ObserveCell(Observer, '50', 'change first CountApprox is 0');
        ObserveCell(Observer, '50', 'none CountApprox');
        Observer.Expect('open first IsEmpty', 'No');
        Observer.Expect('open last IsEmpty', 'Yes');
        Observer.Expect('change first IsEmpty', 'No');
        Observer.Expect('none IsEmpty', 'error: You must choose a company before you can access the "Accounting Period" table.');
        Observer.Expect('open first FindFirst', 'Yes');
        Observer.Expect('open last FindFirst', 'No');
        Observer.Expect('change first FindFirst', 'Yes');
        Observer.Expect('none FindFirst', 'error: You must choose a company before you can access the "Accounting Period" table.');
        Observer.Expect('open first Count is 0', 'No');
        Observer.Expect('open last Count is 0', 'Yes');
        Observer.Expect('change first Count is 0', 'No');
        Observer.Expect('none Count', 'error: You must choose a company before you can access the "Accounting Period" table.');
        Observer.Expect('open first CountApprox is 0', 'No');
        Observer.Expect('open last CountApprox is 0', 'Yes');
        Observer.Expect('change first CountApprox is 0', 'No');
        Observer.Expect('none CountApprox', 'error: You must choose a company before you can access the "Accounting Period" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NoCompanyRecordCalculatesFlowFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'none ff', 'CalcFields 10');
        ObserveCell(Observer, 'none ff', 'FieldRef 10');
        ObserveCell(Observer, 'none ff', 'CalcFields 15');
        ObserveCell(Observer, 'none ff', 'FieldRef 15');
        ObserveCell(Observer, 'none ff', 'CalcFields 16');
        ObserveCell(Observer, 'none ff', 'FieldRef 16');
        ObserveCell(Observer, 'none ff', 'CalcFields 17');
        ObserveCell(Observer, 'none ff', 'FieldRef 17');
        ObserveCell(Observer, 'none ff', 'CalcFields 18');
        ObserveCell(Observer, 'none ff', 'FieldRef 18');
        ObserveCell(Observer, 'none ff', 'CalcFields 22');
        ObserveCell(Observer, 'none ff', 'FieldRef 22');
        ObserveCell(Observer, 'none ff', 'CalcFields 23');
        ObserveCell(Observer, 'none ff', 'FieldRef 23');
        ObserveCell(Observer, 'none ff', 'CalcFields 24');
        ObserveCell(Observer, 'none ff', 'FieldRef 24');
        Observer.Expect('CalcFields 10', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('FieldRef 10', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('CalcFields 15', 'error: You must choose a company before you can access the "LT NCF Leaf" table.');
        Observer.Expect('FieldRef 15', 'error: You must choose a company before you can access the "LT NCF Leaf" table.');
        Observer.Expect('CalcFields 16', 'error: You must choose a company before you can access the "LT NCF Mid" table.');
        Observer.Expect('FieldRef 16', 'error: You must choose a company before you can access the "LT NCF Mid" table.');
        Observer.Expect('CalcFields 17', 'error: You must choose a company before you can access the "LT NCF Mid" table.');
        Observer.Expect('FieldRef 17', 'error: You must choose a company before you can access the "LT NCF Mid" table.');
        Observer.Expect('CalcFields 18', 'error: You must choose a company before you can access the "LT NCF Leaf" table.');
        Observer.Expect('FieldRef 18', 'error: You must choose a company before you can access the "LT NCF Leaf" table.');
        Observer.Expect('CalcFields 22', '2');
        Observer.Expect('FieldRef 22', '2');
        Observer.Expect('CalcFields 23', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('FieldRef 23', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('CalcFields 24', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Expect('FieldRef 24', 'error: You must choose a company before you can access the "LT NCF Line" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NamedCompanySortedByFlowFieldOverOwnTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'sort line', 'FindSet');
        ObserveCell(Observer, 'sort line', 'FindSet desc');
        ObserveCell(Observer, 'sort line', 'FindFirst');
        ObserveCell(Observer, 'sort line', 'FindLast');
        ObserveCell(Observer, 'sort line', 'Find -');
        ObserveCell(Observer, 'sort line', 'Find +');
        Observer.Expect('FindSet', 'B A ');
        Observer.Expect('FindSet desc', 'A B ');
        Observer.Expect('FindFirst', 'B 0/0/No');
        Observer.Expect('FindLast', 'A 2/0/No');
        Observer.Expect('Find -', 'B 0/0/No');
        Observer.Expect('Find +', 'A 2/0/No');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NamedCompanySortedByFlowFieldOverSharedTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'sort global', 'FindSet');
        ObserveCell(Observer, 'sort global', 'FindSet desc');
        ObserveCell(Observer, 'sort global', 'FindFirst');
        ObserveCell(Observer, 'sort global', 'FindLast');
        ObserveCell(Observer, 'sort global', 'Find -');
        ObserveCell(Observer, 'sort global', 'Find +');
        Observer.Expect('FindSet', 'B A ');
        Observer.Expect('FindSet desc', 'A B ');
        Observer.Expect('FindFirst', 'B 0/0/No');
        Observer.Expect('FindLast', 'A 0/1/No');
        Observer.Expect('Find -', 'B 0/0/No');
        Observer.Expect('Find +', 'A 0/1/No');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NamedCompanySortedByFlowFieldOverAccountingPeriod()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'sort 50', 'FindSet');
        ObserveCell(Observer, 'sort 50', 'FindSet desc');
        ObserveCell(Observer, 'sort 50', 'FindFirst');
        ObserveCell(Observer, 'sort 50', 'FindLast');
        ObserveCell(Observer, 'sort 50', 'Find -');
        ObserveCell(Observer, 'sort 50', 'Find +');
        Observer.Expect('FindSet', 'B A ');
        Observer.Expect('FindSet desc', 'A B ');
        Observer.Expect('FindFirst', 'B 0/0/No');
        Observer.Expect('FindLast', 'A 0/0/Yes');
        Observer.Expect('Find -', 'B 0/0/No');
        Observer.Expect('Find +', 'A 0/0/Yes');
        Observer.Verify();
    end;
}
