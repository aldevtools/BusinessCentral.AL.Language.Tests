// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-flowfields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT NCF Line, LT NCF Global Line, LT NCF Head, LT NCF Read, LT NCF Subs
//   (NciFlowField.al).
// Question: what per-database install code (no company chosen) reads with FlowFields, CalcFields and CountApprox.
// Measured on BC 28.5 (local container), standalone app with these objects: a record that names a company calculates FlowFields over that
//   company's rows. A record that names none raises "You must choose a company before you can access the "<caption>"
//   table." with the caption of the FlowField's source table for CalcFields, and answers a FlowField over a
//   DataPerCompany = false table. A Microsoft table without a Caption names itself in the text.
// Not asserted: which companies hold rows of Microsoft tables (it differs between BC versions) and their row counts, and
//   the error code (DB:Ok was measured). Expected values over those tables follow from the install's own read of them.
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
        P: Boolean;
        S: Boolean;
    begin
        P := HasMsRows('50', 'first');
        S := HasMsRows('308', 'first');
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
        Observer.Expect('CalcFields 50', StrSubstNo('%1 %2', P, P));
        Observer.Expect('CalcFields 308', StrSubstNo('%1 %2', S, S));
        Observer.Expect('CalcFields blob', 'Yes');
        Observer.Expect('CalcFields none key', '0 No 0  0');
        Observer.Expect('Count FF app', '1');
        Observer.Expect('Count FF number', '1');
        Observer.Expect('Count FF global', '1');
        Observer.Expect('Count FF 50', Pick(P, '2', '0'));
        Observer.Expect('Count FF 308', Pick(S, '2', '0'));
        Observer.Expect('Count FF 50 no', Pick(P, '0', '2'));
        Observer.Expect('IsEmpty FF app', 'No');
        Observer.Expect('IsEmpty FF 50', Format(not P));
        Observer.Expect('FindFirst FF app', 'Yes A');
        Observer.Expect('FindFirst FF 50', Pick(P, 'Yes A', 'No '));
        Observer.Expect('FindSet FF app', 'A: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF global', 'A: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF 50', Pick(P, 'A: 0 No 0  0 g0 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ', 'none'));
        Observer.Expect('FindSet FF 308', Pick(S, 'A: 0 No 0  0 g0 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ', 'none'));
        Observer.Expect('FindSet auto app', 'A: 2 Yes 7 words A1 4 g0 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet auto global', 'A: 0 No 0  0 g1 pNo No sNo No; B: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet auto 50', StrSubstNo('A: 0 No 0  0 g0 p%1 %1 sNo No; B: 0 No 0  0 g0 p%1 %1 sNo No; ', P));
        Observer.Expect('FindSet auto 308', StrSubstNo('A: 0 No 0  0 g0 pNo No s%1 %1; B: 0 No 0  0 g0 pNo No s%1 %1; ', S));
        Observer.Expect('Get auto app', 'Yes 2');
        Observer.Expect('Get auto 50', 'Yes ' + Format(P));
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_HeadRecordNamesTheOtherCompany()
    var
        Observer: Codeunit "Probe Observer";
        P: Boolean;
    begin
        P := HasMsRows('50', 'last');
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
        Observer.Expect('CalcFields 50', StrSubstNo('%1 %2', P, P));
        Observer.Expect('CalcFields blob', 'Yes');
        Observer.Expect('CalcFields none key', '0 No 0  0');
        Observer.Expect('Count FF app', '1');
        Observer.Expect('Count FF number', '1');
        Observer.Expect('Count FF global', '1');
        Observer.Expect('Count FF 50', Pick(P, '1', '0'));
        Observer.Expect('Count FF 50 no', Pick(P, '0', '1'));
        Observer.Expect('IsEmpty FF app', 'No');
        Observer.Expect('IsEmpty FF 50', Format(not P));
        Observer.Expect('FindFirst FF app', 'Yes C');
        Observer.Expect('FindFirst FF 50', Pick(P, 'Yes C', 'No '));
        Observer.Expect('FindSet FF app', 'C: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF global', 'C: 0 No 0  0 g0 pNo No sNo No; ');
        Observer.Expect('FindSet FF 50', Pick(P, 'C: 0 No 0  0 g0 pNo No sNo No; ', 'none'));
        Observer.Expect('FindSet auto app', 'C: 3 Yes 18 words C1 7 g0 pNo No sNo No; ');
        Observer.Expect('FindSet auto global', 'C: 0 No 0  0 g4 pNo No sNo No; ');
        Observer.Expect('FindSet auto 50', StrSubstNo('C: 0 No 0  0 g0 p%1 %1 sNo No; ', P));
        Observer.Expect('Get auto app', 'Yes 3');
        Observer.Expect('Get auto 50', 'Yes ' + Format(P));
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
        P: Boolean;
    begin
        P := HasMsRows('50', 'first');
        ObserveCell(Observer, 'ref first', 'CountApprox');
        ObserveCell(Observer, 'ref first', 'CalcField app');
        ObserveCell(Observer, 'ref first', 'CalcField 50');
        ObserveCell(Observer, 'ref first', 'Count FF app');
        ObserveCell(Observer, 'ref first', 'Count FF 50');
        ObserveCell(Observer, 'ref first', 'FindSet auto app');
        ObserveCell(Observer, 'ref first', 'FindSet auto 50');
        Observer.Expect('CountApprox', '2');
        Observer.Expect('CalcField app', '2');
        Observer.Expect('CalcField 50', Format(P));
        Observer.Expect('Count FF app', '1');
        Observer.Expect('Count FF 50', Pick(P, '2', '0'));
        Observer.Expect('FindSet auto app', '2 0 ');
        Observer.Expect('FindSet auto 50', StrSubstNo('%1 %1 ', P));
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

    // Which companies hold rows of a Microsoft table differs between BC versions and artifacts, so no test asserts it.
    // Asserted: a read through a named company succeeds, the reads of one install agree, and no company raises the error.
    local procedure VerifyMsReads(Grp: Text; TableCaption: Text)
    var
        Observer: Codeunit "Probe Observer";
        NoCompany: Text;
    begin
        NoCompany := StrSubstNo('error: You must choose a company before you can access the "%1" table.', TableCaption);
        ExpectMsReads(Observer, Grp, 'open first ', HasMsRows(Grp, 'first'));
        ExpectMsReads(Observer, Grp, 'open last ', HasMsRows(Grp, 'last'));
        ExpectMsReads(Observer, Grp, 'change first ', HasMsRows(Grp, 'first'));
        ObserveCell(Observer, Grp, 'none IsEmpty');
        ObserveCell(Observer, Grp, 'none FindFirst');
        ObserveCell(Observer, Grp, 'none Count');
        ObserveCell(Observer, Grp, 'none CountApprox');
        Observer.Expect('none IsEmpty', NoCompany);
        Observer.Expect('none FindFirst', NoCompany);
        Observer.Expect('none Count', NoCompany);
        Observer.Expect('none CountApprox', NoCompany);
        Observer.Verify();
    end;

    local procedure ExpectMsReads(var Observer: Codeunit "Probe Observer"; Grp: Text; Via: Text; HasRows: Boolean)
    begin
        ObserveCell(Observer, Grp, Via + 'IsEmpty');
        ObserveCell(Observer, Grp, Via + 'FindFirst');
        ObserveCell(Observer, Grp, Via + 'Count is 0');
        ObserveCell(Observer, Grp, Via + 'CountApprox is 0');
        Observer.Expect(Via + 'IsEmpty', Format(not HasRows));
        Observer.Expect(Via + 'FindFirst', Format(HasRows));
        Observer.Expect(Via + 'Count is 0', Format(not HasRows));
        Observer.Expect(Via + 'CountApprox is 0', Format(not HasRows));
    end;

    // What the install read of the named company itself: 'first' or 'last'.
    local procedure HasMsRows(Grp: Text; Company: Text): Boolean
    var
        Log: Record "LT NCF Read";
    begin
        Log.Get(Grp, 'open ' + Company + ' IsEmpty');
        if not (Log.Facts in ['Yes', 'No']) then
            Error('Table %1, company %2: the install read gave %3', Grp, Company, Log.Facts);
        exit(Log.Facts = 'No');
    end;

    local procedure Pick(Condition: Boolean; IfTrue: Text; IfFalse: Text): Text
    begin
        if Condition then
            exit(IfTrue);
        exit(IfFalse);
    end;

    [Test]
    procedure PerDatabase_RetentionPolicySetup()
    begin
        VerifyMsReads('3901', 'Retention Policy Setup');
    end;

    [Test]
    procedure PerDatabase_EmailOutbox()
    begin
        VerifyMsReads('8888', 'Email Outbox');
    end;

    [Test]
    procedure PerDatabase_AccountingPeriod()
    begin
        VerifyMsReads('50', 'Accounting Period');
    end;
}
