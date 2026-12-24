// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-open-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT NCI Rows, LT NCI Captioned, LT NCI Read, LT NCI Subs (NciNamedCompany.al);
//   LT NCI XA Rows (al-language-xapp-a/NciXaRows.al).
// Question: what per-database install code (no company chosen) reads through a record that names a company which holds rows.
// Measured on BC 28.5 (standalone app with the same reads): a record that names a company (Record.ChangeCompany,
//   RecordRef.Open(No, false, Company), RecordRef.ChangeCompany) reads that company's rows as a test session does; only a
//   record that names no company raises "You must choose a company before you can access the "<caption>" table.".
//   The error code was DB:Ok; it is logged and not asserted here.
// Not measured here: other writes on a named company, CalcFields, CalcSums, CountApprox, GetBySystemId, LockTable,
//   Find('+'); Get, FindLast, Find('-') and FindSet on the Microsoft tables; upgrade code.
// BC versions: 27 - 29
codeunit 75439 "LT NCI Named Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Grp: Text; Cell: Text)
    var
        Log: Record "LT NCI Read";
    begin
        if Log.Get(Grp, Cell) then
            Observer.Observe(Cell, Log.Facts)
        else
            Observer.Observe(Cell, 'not read');
    end;

    local procedure CountIn(TableNo: Integer; Company: Text): Text
    var
        R: RecordRef;
    begin
        R.Open(TableNo, false, CopyStr(Company, 1, 30));
        exit(Format(R.Count()));
    end;

    [Test]
    procedure PerCompanyInstall_WritesBothCompanies()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, 'seed', '75437 insert A');
        ObserveCell(Observer, 'seed', '75437 insert B');
        ObserveCell(Observer, 'seed', '75437 changecompany');
        ObserveCell(Observer, 'seed', '75437 insert C other');
        ObserveCell(Observer, 'seed', '75438 insert A');
        ObserveCell(Observer, 'seed', '75438 insert B');
        ObserveCell(Observer, 'seed', '75438 changecompany');
        ObserveCell(Observer, 'seed', '75438 insert C other');
        Observer.Expect('75437 insert A', 'Yes');
        Observer.Expect('75437 insert B', 'Yes');
        Observer.Expect('75437 changecompany', 'Yes');
        Observer.Expect('75437 insert C other', 'Yes');
        Observer.Expect('75438 insert A', 'Yes');
        Observer.Expect('75438 insert B', 'Yes');
        Observer.Expect('75438 changecompany', 'Yes');
        Observer.Expect('75438 insert C other', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TestSession_ReadsTheRowsOfBothCompanies()
    var
        Observer: Codeunit "Probe Observer";
        Company: Record Company;
        First: Text[30];
    begin
        Company.FindFirst();
        First := Company.Name;
        Company.FindLast();
        Observer.Observe('session company is the first one', Format(CompanyName() = First));
        Observer.Observe('75437 session company', CountIn(75437, First));
        Observer.Observe('75437 other company', CountIn(75437, Company.Name));
        Observer.Observe('75438 session company', CountIn(75438, First));
        Observer.Observe('75438 other company', CountIn(75438, Company.Name));
        Observer.Observe('88570 session company', CountIn(88570, First));
        Observer.Observe('88570 other company', CountIn(88570, Company.Name));
        Observer.Expect('session company is the first one', 'Yes');
        Observer.Expect('75437 session company', '2');
        Observer.Expect('75437 other company', '1');
        Observer.Expect('75438 session company', '2');
        Observer.Expect('75438 other company', '1');
        Observer.Expect('88570 session company', '2');
        Observer.Expect('88570 other company', '1');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_Record_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 rec session', 'IsEmpty');
        ObserveCell(Observer, '75437 rec session', 'Count');
        ObserveCell(Observer, '75437 rec session', 'Count filtered');
        ObserveCell(Observer, '75437 rec session', 'FindFirst');
        ObserveCell(Observer, '75437 rec session', 'FindLast');
        ObserveCell(Observer, '75437 rec session', 'Find -');
        ObserveCell(Observer, '75437 rec session', 'Find = found');
        ObserveCell(Observer, '75437 rec session', 'Find = none');
        ObserveCell(Observer, '75437 rec session', 'Get found');
        ObserveCell(Observer, '75437 rec session', 'Get none');
        ObserveCell(Observer, '75437 rec session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_Record_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 rec other', 'IsEmpty');
        ObserveCell(Observer, '75437 rec other', 'Count');
        ObserveCell(Observer, '75437 rec other', 'Count filtered');
        ObserveCell(Observer, '75437 rec other', 'FindFirst');
        ObserveCell(Observer, '75437 rec other', 'FindLast');
        ObserveCell(Observer, '75437 rec other', 'Find -');
        ObserveCell(Observer, '75437 rec other', 'Find = found');
        ObserveCell(Observer, '75437 rec other', 'Find = none');
        ObserveCell(Observer, '75437 rec other', 'Get found');
        ObserveCell(Observer, '75437 rec other', 'Get none');
        ObserveCell(Observer, '75437 rec other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_RecordRefOpen_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 open session', 'IsEmpty');
        ObserveCell(Observer, '75437 open session', 'Count');
        ObserveCell(Observer, '75437 open session', 'Count filtered');
        ObserveCell(Observer, '75437 open session', 'FindFirst');
        ObserveCell(Observer, '75437 open session', 'FindLast');
        ObserveCell(Observer, '75437 open session', 'Find -');
        ObserveCell(Observer, '75437 open session', 'Find = found');
        ObserveCell(Observer, '75437 open session', 'Find = none');
        ObserveCell(Observer, '75437 open session', 'Get found');
        ObserveCell(Observer, '75437 open session', 'Get none');
        ObserveCell(Observer, '75437 open session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_RecordRefOpen_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 open other', 'IsEmpty');
        ObserveCell(Observer, '75437 open other', 'Count');
        ObserveCell(Observer, '75437 open other', 'Count filtered');
        ObserveCell(Observer, '75437 open other', 'FindFirst');
        ObserveCell(Observer, '75437 open other', 'FindLast');
        ObserveCell(Observer, '75437 open other', 'Find -');
        ObserveCell(Observer, '75437 open other', 'Find = found');
        ObserveCell(Observer, '75437 open other', 'Find = none');
        ObserveCell(Observer, '75437 open other', 'Get found');
        ObserveCell(Observer, '75437 open other', 'Get none');
        ObserveCell(Observer, '75437 open other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_RecordRefChangeCompany_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 refcc session', 'IsEmpty');
        ObserveCell(Observer, '75437 refcc session', 'Count');
        ObserveCell(Observer, '75437 refcc session', 'Count filtered');
        ObserveCell(Observer, '75437 refcc session', 'FindFirst');
        ObserveCell(Observer, '75437 refcc session', 'FindLast');
        ObserveCell(Observer, '75437 refcc session', 'Find -');
        ObserveCell(Observer, '75437 refcc session', 'Find = found');
        ObserveCell(Observer, '75437 refcc session', 'Find = none');
        ObserveCell(Observer, '75437 refcc session', 'Get found');
        ObserveCell(Observer, '75437 refcc session', 'Get none');
        ObserveCell(Observer, '75437 refcc session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_RecordRefChangeCompany_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 refcc other', 'IsEmpty');
        ObserveCell(Observer, '75437 refcc other', 'Count');
        ObserveCell(Observer, '75437 refcc other', 'Count filtered');
        ObserveCell(Observer, '75437 refcc other', 'FindFirst');
        ObserveCell(Observer, '75437 refcc other', 'FindLast');
        ObserveCell(Observer, '75437 refcc other', 'Find -');
        ObserveCell(Observer, '75437 refcc other', 'Find = found');
        ObserveCell(Observer, '75437 refcc other', 'Find = none');
        ObserveCell(Observer, '75437 refcc other', 'Get found');
        ObserveCell(Observer, '75437 refcc other', 'Get none');
        ObserveCell(Observer, '75437 refcc other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_Record_NoCompanyNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 none-rec', 'IsEmpty');
        ObserveCell(Observer, '75437 none-rec', 'Count');
        ObserveCell(Observer, '75437 none-rec', 'Count filtered');
        ObserveCell(Observer, '75437 none-rec', 'FindFirst');
        ObserveCell(Observer, '75437 none-rec', 'FindLast');
        ObserveCell(Observer, '75437 none-rec', 'Find -');
        ObserveCell(Observer, '75437 none-rec', 'Find = found');
        ObserveCell(Observer, '75437 none-rec', 'Find = none');
        ObserveCell(Observer, '75437 none-rec', 'Get found');
        ObserveCell(Observer, '75437 none-rec', 'Get none');
        ObserveCell(Observer, '75437 none-rec', 'FindSet Next');
        Observer.Expect('IsEmpty', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Count', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Count filtered', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('FindFirst', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('FindLast', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Find -', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Find = found', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Find = none', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Get found', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Get none', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('FindSet Next', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Plain_RecordRefOpen_NoCompanyNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75437 none-ref', 'IsEmpty');
        ObserveCell(Observer, '75437 none-ref', 'Count');
        ObserveCell(Observer, '75437 none-ref', 'Count filtered');
        ObserveCell(Observer, '75437 none-ref', 'FindFirst');
        ObserveCell(Observer, '75437 none-ref', 'FindLast');
        ObserveCell(Observer, '75437 none-ref', 'Find -');
        ObserveCell(Observer, '75437 none-ref', 'Find = found');
        ObserveCell(Observer, '75437 none-ref', 'Find = none');
        ObserveCell(Observer, '75437 none-ref', 'Get found');
        ObserveCell(Observer, '75437 none-ref', 'Get none');
        ObserveCell(Observer, '75437 none-ref', 'FindSet Next');
        Observer.Expect('IsEmpty', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Count', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Count filtered', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('FindFirst', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('FindLast', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Find -', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Find = found', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Find = none', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Get found', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('Get none', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Expect('FindSet Next', 'error: You must choose a company before you can access the "LT NCI Rows" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_Record_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 rec session', 'IsEmpty');
        ObserveCell(Observer, '75438 rec session', 'Count');
        ObserveCell(Observer, '75438 rec session', 'Count filtered');
        ObserveCell(Observer, '75438 rec session', 'FindFirst');
        ObserveCell(Observer, '75438 rec session', 'FindLast');
        ObserveCell(Observer, '75438 rec session', 'Find -');
        ObserveCell(Observer, '75438 rec session', 'Find = found');
        ObserveCell(Observer, '75438 rec session', 'Find = none');
        ObserveCell(Observer, '75438 rec session', 'Get found');
        ObserveCell(Observer, '75438 rec session', 'Get none');
        ObserveCell(Observer, '75438 rec session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_Record_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 rec other', 'IsEmpty');
        ObserveCell(Observer, '75438 rec other', 'Count');
        ObserveCell(Observer, '75438 rec other', 'Count filtered');
        ObserveCell(Observer, '75438 rec other', 'FindFirst');
        ObserveCell(Observer, '75438 rec other', 'FindLast');
        ObserveCell(Observer, '75438 rec other', 'Find -');
        ObserveCell(Observer, '75438 rec other', 'Find = found');
        ObserveCell(Observer, '75438 rec other', 'Find = none');
        ObserveCell(Observer, '75438 rec other', 'Get found');
        ObserveCell(Observer, '75438 rec other', 'Get none');
        ObserveCell(Observer, '75438 rec other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_RecordRefOpen_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 open session', 'IsEmpty');
        ObserveCell(Observer, '75438 open session', 'Count');
        ObserveCell(Observer, '75438 open session', 'Count filtered');
        ObserveCell(Observer, '75438 open session', 'FindFirst');
        ObserveCell(Observer, '75438 open session', 'FindLast');
        ObserveCell(Observer, '75438 open session', 'Find -');
        ObserveCell(Observer, '75438 open session', 'Find = found');
        ObserveCell(Observer, '75438 open session', 'Find = none');
        ObserveCell(Observer, '75438 open session', 'Get found');
        ObserveCell(Observer, '75438 open session', 'Get none');
        ObserveCell(Observer, '75438 open session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_RecordRefOpen_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 open other', 'IsEmpty');
        ObserveCell(Observer, '75438 open other', 'Count');
        ObserveCell(Observer, '75438 open other', 'Count filtered');
        ObserveCell(Observer, '75438 open other', 'FindFirst');
        ObserveCell(Observer, '75438 open other', 'FindLast');
        ObserveCell(Observer, '75438 open other', 'Find -');
        ObserveCell(Observer, '75438 open other', 'Find = found');
        ObserveCell(Observer, '75438 open other', 'Find = none');
        ObserveCell(Observer, '75438 open other', 'Get found');
        ObserveCell(Observer, '75438 open other', 'Get none');
        ObserveCell(Observer, '75438 open other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_RecordRefChangeCompany_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 refcc session', 'IsEmpty');
        ObserveCell(Observer, '75438 refcc session', 'Count');
        ObserveCell(Observer, '75438 refcc session', 'Count filtered');
        ObserveCell(Observer, '75438 refcc session', 'FindFirst');
        ObserveCell(Observer, '75438 refcc session', 'FindLast');
        ObserveCell(Observer, '75438 refcc session', 'Find -');
        ObserveCell(Observer, '75438 refcc session', 'Find = found');
        ObserveCell(Observer, '75438 refcc session', 'Find = none');
        ObserveCell(Observer, '75438 refcc session', 'Get found');
        ObserveCell(Observer, '75438 refcc session', 'Get none');
        ObserveCell(Observer, '75438 refcc session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_RecordRefChangeCompany_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 refcc other', 'IsEmpty');
        ObserveCell(Observer, '75438 refcc other', 'Count');
        ObserveCell(Observer, '75438 refcc other', 'Count filtered');
        ObserveCell(Observer, '75438 refcc other', 'FindFirst');
        ObserveCell(Observer, '75438 refcc other', 'FindLast');
        ObserveCell(Observer, '75438 refcc other', 'Find -');
        ObserveCell(Observer, '75438 refcc other', 'Find = found');
        ObserveCell(Observer, '75438 refcc other', 'Find = none');
        ObserveCell(Observer, '75438 refcc other', 'Get found');
        ObserveCell(Observer, '75438 refcc other', 'Get none');
        ObserveCell(Observer, '75438 refcc other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_Record_NoCompanyNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 none-rec', 'IsEmpty');
        ObserveCell(Observer, '75438 none-rec', 'Count');
        ObserveCell(Observer, '75438 none-rec', 'Count filtered');
        ObserveCell(Observer, '75438 none-rec', 'FindFirst');
        ObserveCell(Observer, '75438 none-rec', 'FindLast');
        ObserveCell(Observer, '75438 none-rec', 'Find -');
        ObserveCell(Observer, '75438 none-rec', 'Find = found');
        ObserveCell(Observer, '75438 none-rec', 'Find = none');
        ObserveCell(Observer, '75438 none-rec', 'Get found');
        ObserveCell(Observer, '75438 none-rec', 'Get none');
        ObserveCell(Observer, '75438 none-rec', 'FindSet Next');
        Observer.Expect('IsEmpty', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Count', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Count filtered', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('FindFirst', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('FindLast', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Find -', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Find = found', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Find = none', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Get found', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Get none', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('FindSet Next', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_Captioned_RecordRefOpen_NoCompanyNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '75438 none-ref', 'IsEmpty');
        ObserveCell(Observer, '75438 none-ref', 'Count');
        ObserveCell(Observer, '75438 none-ref', 'Count filtered');
        ObserveCell(Observer, '75438 none-ref', 'FindFirst');
        ObserveCell(Observer, '75438 none-ref', 'FindLast');
        ObserveCell(Observer, '75438 none-ref', 'Find -');
        ObserveCell(Observer, '75438 none-ref', 'Find = found');
        ObserveCell(Observer, '75438 none-ref', 'Find = none');
        ObserveCell(Observer, '75438 none-ref', 'Get found');
        ObserveCell(Observer, '75438 none-ref', 'Get none');
        ObserveCell(Observer, '75438 none-ref', 'FindSet Next');
        Observer.Expect('IsEmpty', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Count', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Count filtered', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('FindFirst', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('FindLast', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Find -', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Find = found', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Find = none', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Get found', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('Get none', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Expect('FindSet Next', 'error: You must choose a company before you can access the "Other Words" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_Record_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 rec session', 'IsEmpty');
        ObserveCell(Observer, '88570 rec session', 'Count');
        ObserveCell(Observer, '88570 rec session', 'Count filtered');
        ObserveCell(Observer, '88570 rec session', 'FindFirst');
        ObserveCell(Observer, '88570 rec session', 'FindLast');
        ObserveCell(Observer, '88570 rec session', 'Find -');
        ObserveCell(Observer, '88570 rec session', 'Find = found');
        ObserveCell(Observer, '88570 rec session', 'Find = none');
        ObserveCell(Observer, '88570 rec session', 'Get found');
        ObserveCell(Observer, '88570 rec session', 'Get none');
        ObserveCell(Observer, '88570 rec session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_Record_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 rec other', 'IsEmpty');
        ObserveCell(Observer, '88570 rec other', 'Count');
        ObserveCell(Observer, '88570 rec other', 'Count filtered');
        ObserveCell(Observer, '88570 rec other', 'FindFirst');
        ObserveCell(Observer, '88570 rec other', 'FindLast');
        ObserveCell(Observer, '88570 rec other', 'Find -');
        ObserveCell(Observer, '88570 rec other', 'Find = found');
        ObserveCell(Observer, '88570 rec other', 'Find = none');
        ObserveCell(Observer, '88570 rec other', 'Get found');
        ObserveCell(Observer, '88570 rec other', 'Get none');
        ObserveCell(Observer, '88570 rec other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_RecordRefOpen_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 open session', 'IsEmpty');
        ObserveCell(Observer, '88570 open session', 'Count');
        ObserveCell(Observer, '88570 open session', 'Count filtered');
        ObserveCell(Observer, '88570 open session', 'FindFirst');
        ObserveCell(Observer, '88570 open session', 'FindLast');
        ObserveCell(Observer, '88570 open session', 'Find -');
        ObserveCell(Observer, '88570 open session', 'Find = found');
        ObserveCell(Observer, '88570 open session', 'Find = none');
        ObserveCell(Observer, '88570 open session', 'Get found');
        ObserveCell(Observer, '88570 open session', 'Get none');
        ObserveCell(Observer, '88570 open session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_RecordRefOpen_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 open other', 'IsEmpty');
        ObserveCell(Observer, '88570 open other', 'Count');
        ObserveCell(Observer, '88570 open other', 'Count filtered');
        ObserveCell(Observer, '88570 open other', 'FindFirst');
        ObserveCell(Observer, '88570 open other', 'FindLast');
        ObserveCell(Observer, '88570 open other', 'Find -');
        ObserveCell(Observer, '88570 open other', 'Find = found');
        ObserveCell(Observer, '88570 open other', 'Find = none');
        ObserveCell(Observer, '88570 open other', 'Get found');
        ObserveCell(Observer, '88570 open other', 'Get none');
        ObserveCell(Observer, '88570 open other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_RecordRefChangeCompany_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 refcc session', 'IsEmpty');
        ObserveCell(Observer, '88570 refcc session', 'Count');
        ObserveCell(Observer, '88570 refcc session', 'Count filtered');
        ObserveCell(Observer, '88570 refcc session', 'FindFirst');
        ObserveCell(Observer, '88570 refcc session', 'FindLast');
        ObserveCell(Observer, '88570 refcc session', 'Find -');
        ObserveCell(Observer, '88570 refcc session', 'Find = found');
        ObserveCell(Observer, '88570 refcc session', 'Find = none');
        ObserveCell(Observer, '88570 refcc session', 'Get found');
        ObserveCell(Observer, '88570 refcc session', 'Get none');
        ObserveCell(Observer, '88570 refcc session', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '2');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes A/10');
        Observer.Expect('FindLast', 'Yes B/20');
        Observer.Expect('Find -', 'Yes A/10');
        Observer.Expect('Find = found', 'Yes A/10');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes A/10');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes A/10 next=1 B/20 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_RecordRefChangeCompany_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 refcc other', 'IsEmpty');
        ObserveCell(Observer, '88570 refcc other', 'Count');
        ObserveCell(Observer, '88570 refcc other', 'Count filtered');
        ObserveCell(Observer, '88570 refcc other', 'FindFirst');
        ObserveCell(Observer, '88570 refcc other', 'FindLast');
        ObserveCell(Observer, '88570 refcc other', 'Find -');
        ObserveCell(Observer, '88570 refcc other', 'Find = found');
        ObserveCell(Observer, '88570 refcc other', 'Find = none');
        ObserveCell(Observer, '88570 refcc other', 'Get found');
        ObserveCell(Observer, '88570 refcc other', 'Get none');
        ObserveCell(Observer, '88570 refcc other', 'FindSet Next');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count', '1');
        Observer.Expect('Count filtered', '1');
        Observer.Expect('FindFirst', 'Yes C/30');
        Observer.Expect('FindLast', 'Yes C/30');
        Observer.Expect('Find -', 'Yes C/30');
        Observer.Expect('Find = found', 'Yes C/30');
        Observer.Expect('Find = none', 'No Z/0');
        Observer.Expect('Get found', 'Yes C/30');
        Observer.Expect('Get none', 'No /0');
        Observer.Expect('FindSet Next', 'Yes C/30 next=0');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_Record_NoCompanyNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 none-rec', 'IsEmpty');
        ObserveCell(Observer, '88570 none-rec', 'Count');
        ObserveCell(Observer, '88570 none-rec', 'Count filtered');
        ObserveCell(Observer, '88570 none-rec', 'FindFirst');
        ObserveCell(Observer, '88570 none-rec', 'FindLast');
        ObserveCell(Observer, '88570 none-rec', 'Find -');
        ObserveCell(Observer, '88570 none-rec', 'Find = found');
        ObserveCell(Observer, '88570 none-rec', 'Find = none');
        ObserveCell(Observer, '88570 none-rec', 'Get found');
        ObserveCell(Observer, '88570 none-rec', 'Get none');
        ObserveCell(Observer, '88570 none-rec', 'FindSet Next');
        Observer.Expect('IsEmpty', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Count', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Count filtered', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('FindFirst', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('FindLast', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Find -', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Find = found', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Find = none', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Get found', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Get none', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('FindSet Next', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_DependencyApp_RecordRefOpen_NoCompanyNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '88570 none-ref', 'IsEmpty');
        ObserveCell(Observer, '88570 none-ref', 'Count');
        ObserveCell(Observer, '88570 none-ref', 'Count filtered');
        ObserveCell(Observer, '88570 none-ref', 'FindFirst');
        ObserveCell(Observer, '88570 none-ref', 'FindLast');
        ObserveCell(Observer, '88570 none-ref', 'Find -');
        ObserveCell(Observer, '88570 none-ref', 'Find = found');
        ObserveCell(Observer, '88570 none-ref', 'Find = none');
        ObserveCell(Observer, '88570 none-ref', 'Get found');
        ObserveCell(Observer, '88570 none-ref', 'Get none');
        ObserveCell(Observer, '88570 none-ref', 'FindSet Next');
        Observer.Expect('IsEmpty', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Count', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Count filtered', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('FindFirst', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('FindLast', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Find -', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Find = found', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Find = none', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Get found', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('Get none', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Expect('FindSet Next', 'error: You must choose a company before you can access the "LT NCI XA Rows" table.');
        Observer.Verify();
    end;

    // Zero or not is known from the database the app is installed into: the first company has rows in tables 50 and 308,
    // the last one has rows in 308 only. No row count is asserted, because it differs between artifacts.
    [Test]
    procedure PerDatabase_AccountingPeriod_RecordRefOpen_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '50 open session', 'IsEmpty');
        ObserveCell(Observer, '50 open session', 'Count is 0');
        ObserveCell(Observer, '50 open session', 'FindFirst');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count is 0', 'No');
        Observer.Expect('FindFirst', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_AccountingPeriod_RecordRefOpen_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '50 open other', 'IsEmpty');
        ObserveCell(Observer, '50 open other', 'Count is 0');
        ObserveCell(Observer, '50 open other', 'FindFirst');
        Observer.Expect('IsEmpty', 'Yes');
        Observer.Expect('Count is 0', 'Yes');
        Observer.Expect('FindFirst', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_AccountingPeriod_RecordRefChangeCompany_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '50 refcc session', 'IsEmpty');
        ObserveCell(Observer, '50 refcc session', 'Count is 0');
        ObserveCell(Observer, '50 refcc session', 'FindFirst');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count is 0', 'No');
        Observer.Expect('FindFirst', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_AccountingPeriod_RecordRefChangeCompany_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '50 refcc other', 'IsEmpty');
        ObserveCell(Observer, '50 refcc other', 'Count is 0');
        ObserveCell(Observer, '50 refcc other', 'FindFirst');
        Observer.Expect('IsEmpty', 'Yes');
        Observer.Expect('Count is 0', 'Yes');
        Observer.Expect('FindFirst', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NoSeries_RecordRefOpen_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '308 open session', 'IsEmpty');
        ObserveCell(Observer, '308 open session', 'Count is 0');
        ObserveCell(Observer, '308 open session', 'FindFirst');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count is 0', 'No');
        Observer.Expect('FindFirst', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NoSeries_RecordRefOpen_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '308 open other', 'IsEmpty');
        ObserveCell(Observer, '308 open other', 'Count is 0');
        ObserveCell(Observer, '308 open other', 'FindFirst');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count is 0', 'No');
        Observer.Expect('FindFirst', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NoSeries_RecordRefChangeCompany_SessionCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '308 refcc session', 'IsEmpty');
        ObserveCell(Observer, '308 refcc session', 'Count is 0');
        ObserveCell(Observer, '308 refcc session', 'FindFirst');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count is 0', 'No');
        Observer.Expect('FindFirst', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PerDatabase_NoSeries_RecordRefChangeCompany_OtherCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCell(Observer, '308 refcc other', 'IsEmpty');
        ObserveCell(Observer, '308 refcc other', 'Count is 0');
        ObserveCell(Observer, '308 refcc other', 'FindFirst');
        Observer.Expect('IsEmpty', 'No');
        Observer.Expect('Count is 0', 'No');
        Observer.Expect('FindFirst', 'Yes');
        Observer.Verify();
    end;
}
