// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 83405-83412, 83453
// local object: own tables, one per key shape.
// Probe: written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: every database Time column (any key, or none) holds 23:59:59.999 past the day: it reads back 00:00:00 and sorts and filters
// after every time. Get by 00:00:00 and SetRange on a single-field Time primary key can be answered from rows the session just wrote;
// the "Fresh" tests read after SelectLatestVersion, and where the two differ only the fresh answer is asserted.
// Version differences: none measured (27 and 29 by the CI of the pull request).
// BC versions: 27+

table 83408 "BV2 Time Pk"
{
    fields { field(1; Tm; Time) { } field(2; Id; Integer) { } field(3; Note; Text[30]) { } }
    keys { key(PK; Tm) { Clustered = true; } }
}

codeunit 83405 "BV2 Time Pk"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TimePk_Filters_Bound999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        Observer.Observe('lt999', Cell(R));
        R.SetFilter(Tm, '<=%1', 235959.999T);
        Observer.Observe('le999', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.999T);
        Observer.Observe('gt999', Cell(R));
        R.SetFilter(Tm, '>=%1', 235959.999T);
        Observer.Observe('ge999', Cell(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetFilter(Tm, '<>%1', 235959.999T);
        Observer.Observe('ne999', Cell(R));
        Observer.Expect('lt999', '1523/4');
        Observer.Expect('le999', '15234/5');
        Observer.Expect('gt999', '/0');
        Observer.Expect('ge999', '4/1');
        Observer.Expect('eq999', '/1');
        Observer.Expect('ne999', '1523/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Filters_Midnight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        R.SetFilter(Tm, '<>%1', 000000T);
        Observer.Observe('ne0', Cell(R));
        R.SetFilter(Tm, '>%1', 000000T);
        Observer.Observe('gt0', Cell(R));
        R.SetFilter(Tm, '<%1', 000000T);
        Observer.Observe('lt0', Cell(R));
        R.SetFilter(Tm, '<=%1', 000000T);
        Observer.Observe('le0', Cell(R));
        Observer.Expect('eq0', '1/1');
        Observer.Expect('ne0', '5234/4');
        Observer.Expect('gt0', '5234/4');
        Observer.Expect('lt0', '/0');
        Observer.Expect('le0', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Filters_Ranges()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Tm, 000000T, 235959.999T);
        Observer.Observe('range0', Cell(R));
        R.SetRange(Tm, 120000T, 235959.999T);
        Observer.Observe('range12', Cell(R));
        R.SetFilter(Tm, '<%1', 235959.998T);
        Observer.Observe('lt998', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.997T);
        Observer.Observe('gt997', Cell(R));
        R.SetFilter(Tm, '>%1', 120000T);
        Observer.Observe('gt12', Cell(R));
        R.SetFilter(Tm, '%1|%2', 120000T, 235959.999T);
        Observer.Observe('or12_999', Cell(R));
        Observer.Expect('range0', '15234/5');
        Observer.Expect('range12', '234/3');
        Observer.Expect('lt998', '152/3');
        Observer.Expect('gt997', '4/1');
        Observer.Expect('gt12', '34/2');
        Observer.Expect('or12_999', '24/2');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Sort()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        Observer.Observe('asc', Rows(R));
        R.Ascending(false);
        Observer.Observe('desc', Rows(R));
        R.Ascending(true);
        Observer.Observe('first', Format(R.FindFirst()) + Format(R.Id));
        Observer.Observe('last', Format(R.FindLast()) + Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        Observer.Expect('asc', '15234');
        Observer.Expect('desc', '43251');
        Observer.Expect('first', 'Yes1');
        Observer.Expect('last', 'Yes4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Next_FromNoon()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Id, 2); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('next', Format(R.Next()) + Format(R.Id));
        Observer.Observe('next2', Format(R.Next()) + Format(R.Id));
        R.SetRange(Id, 4); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('after rolled', Format(R.Next()) + Format(R.Id));
        Observer.Observe('back', Format(R.Next(-1)) + Format(R.Id));
        Observer.Expect('next', '13');
        Observer.Expect('next2', '14');
        Observer.Expect('after rolled', '15');
        Observer.Expect('back', '-11');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_DeleteAll_Below()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', Cell(R));
        Observer.Expect('left', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_ModifyAll_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Tm, 235959.999T);
        R.ModifyAll(Note, 'hit');
        R.Reset();
        R.SetRange(Note, 'hit');
        Observer.Observe('hit', Cell(R));
        Observer.Expect('hit', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Modify_KeepsRolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Note := 'x';
        Observer.Observe('modify', Format(R.Modify()));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        // SetRange(000000T) is not asserted here: without a fresh read it answered '4/1' (the rolled row, from the session
        // cache); after SelectLatestVersion the same filter finds row 1 (TimePk_Fresh_Eq0).
        Observer.Expect('modify', 'Yes');
        Observer.Expect('eq999', '/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('get999', GetBy(235959.999T));
        // Get(000000T) is not asserted here: without a fresh read it answered row 4 (the rolled row, from the session cache),
        // after SelectLatestVersion it answers row 1 (TimePk_Fresh_Get0).
        Observer.Observe('get12', GetBy(120000T));
        Observer.Expect('get999', '4 00:00:00');
        Observer.Expect('get12', '2 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Get_NoMidnightRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Id, 1); R.DeleteAll();
        Observer.Observe('get999', GetBy(235959.999T));
        // Get(000000T) is not asserted here: without a fresh read it answered row 4 (from the session cache). No fresh read
        // was measured with the midnight row absent.
        Observer.Observe('get12', GetBy(120000T));
        Observer.Expect('get999', '4 00:00:00');
        Observer.Expect('get12', '2 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Fresh_Get999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        Observer.Observe('get', GetBy(235959.999T));
        Observer.Expect('get', '4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Fresh_Eq999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('cell', Cell(R));
        Observer.Observe('find', Format(R.FindFirst()) + Format(R.Id));
        Observer.Expect('cell', '/1');
        Observer.Expect('find', 'No0');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Fresh_Get0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        Observer.Observe('get', GetBy(000000T));
        Observer.Expect('get', '1 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Fresh_Eq0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        R.SetRange(Tm, 000000T);
        Observer.Observe('cell', Cell(R));
        Observer.Observe('find', Format(R.FindFirst()) + Format(R.Id));
        Observer.Expect('cell', '1/1');
        Observer.Expect('find', 'Yes1');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_GetAfterRead_Delete()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('left', Cell(R));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('left', '5234/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_Rename_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Rename(130000T);
        Observer.Observe('rows', Rows(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        Observer.Expect('rows', '52434');
        Observer.Expect('eq999', '/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_InsertDuplicate_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
    begin
        Seed();
        R.Init(); R.Id := 9; R.Tm := 235959.999T;
        Observer.Observe('insert999', Format(R.Insert()));
        Observer.Observe('rows', Rows(R));
        Observer.Expect('insert999', 'No');
        Observer.Expect('rows', '15234');
        Observer.Verify();
    end;

    [Test]
    procedure TimePk_GetPosition_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Pk";
        R2: Record "BV2 Time Pk";
        P: Text;
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        P := R.GetPosition(false);
        Observer.Observe('pos', P);
        R2.SetPosition(P);
        Observer.Observe('get', Format(R2.Find('=')) + Format(R2.Id));
        Observer.Observe('recid', Format(R.RecordId()));
        Observer.Observe('recget', Format(R2.Get(R.RecordId())) + Format(R2.Id));
        Observer.Expect('pos', 'Field1=0(12:00:00 AM)');
        Observer.Expect('get', 'Yes1');
        Observer.Expect('recid', 'BV2 Time Pk: 12:00:00 AM');
        Observer.Expect('recget', 'Yes1');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "BV2 Time Pk";
    begin
        R.DeleteAll();
        R.Init(); R.Id := 1; R.Tm := 000000T; R.Insert();
        R.Init(); R.Id := 2; R.Tm := 120000T; R.Insert();
        R.Init(); R.Id := 3; R.Tm := 235959.997T; R.Insert();
        R.Init(); R.Id := 4; R.Tm := 235959.999T; R.Insert();
        R.Init(); R.Id := 5; R.Tm := 000000.007T; R.Insert();
    end;

    local procedure Rows(var R: Record "BV2 Time Pk") S: Text
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id);
            until R.Next() = 0;
    end;

    local procedure Cell(var R: Record "BV2 Time Pk"): Text
    begin
        exit(Rows(R) + '/' + Format(R.Count()));
    end;

    local procedure GetBy(T: Time): Text
    var
        R: Record "BV2 Time Pk";
    begin
        if R.Get(T) then
            exit(Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        exit('not found');
    end;
}

table 83409 "BV2 Time CodeTime"
{
    fields { field(1; Tm; Time) { } field(2; Id; Integer) { } field(3; Note; Text[30]) { } field(4; Grp; Code[10]) { } }
    keys { key(PK; Grp, Tm) { Clustered = true; } }
}

codeunit 83406 "BV2 Time CodeTime"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TimeCodeTime_Filters_Bound999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        Observer.Observe('lt999', Cell(R));
        R.SetFilter(Tm, '<=%1', 235959.999T);
        Observer.Observe('le999', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.999T);
        Observer.Observe('gt999', Cell(R));
        R.SetFilter(Tm, '>=%1', 235959.999T);
        Observer.Observe('ge999', Cell(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetFilter(Tm, '<>%1', 235959.999T);
        Observer.Observe('ne999', Cell(R));
        Observer.Expect('lt999', '1523/4');
        Observer.Expect('le999', '15234/5');
        Observer.Expect('gt999', '/0');
        Observer.Expect('ge999', '4/1');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('ne999', '1523/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Filters_Midnight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        R.SetFilter(Tm, '<>%1', 000000T);
        Observer.Observe('ne0', Cell(R));
        R.SetFilter(Tm, '>%1', 000000T);
        Observer.Observe('gt0', Cell(R));
        R.SetFilter(Tm, '<%1', 000000T);
        Observer.Observe('lt0', Cell(R));
        R.SetFilter(Tm, '<=%1', 000000T);
        Observer.Observe('le0', Cell(R));
        Observer.Expect('eq0', '1/1');
        Observer.Expect('ne0', '5234/4');
        Observer.Expect('gt0', '5234/4');
        Observer.Expect('lt0', '/0');
        Observer.Expect('le0', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Filters_Ranges()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Tm, 000000T, 235959.999T);
        Observer.Observe('range0', Cell(R));
        R.SetRange(Tm, 120000T, 235959.999T);
        Observer.Observe('range12', Cell(R));
        R.SetFilter(Tm, '<%1', 235959.998T);
        Observer.Observe('lt998', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.997T);
        Observer.Observe('gt997', Cell(R));
        R.SetFilter(Tm, '>%1', 120000T);
        Observer.Observe('gt12', Cell(R));
        R.SetFilter(Tm, '%1|%2', 120000T, 235959.999T);
        Observer.Observe('or12_999', Cell(R));
        Observer.Expect('range0', '15234/5');
        Observer.Expect('range12', '234/3');
        Observer.Expect('lt998', '152/3');
        Observer.Expect('gt997', '4/1');
        Observer.Expect('gt12', '34/2');
        Observer.Expect('or12_999', '24/2');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Sort()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        Observer.Observe('asc', Rows(R));
        R.Ascending(false);
        Observer.Observe('desc', Rows(R));
        R.Ascending(true);
        Observer.Observe('first', Format(R.FindFirst()) + Format(R.Id));
        Observer.Observe('last', Format(R.FindLast()) + Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        Observer.Expect('asc', '15234');
        Observer.Expect('desc', '43251');
        Observer.Expect('first', 'Yes1');
        Observer.Expect('last', 'Yes4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Next_FromNoon()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Id, 2); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('next', Format(R.Next()) + Format(R.Id));
        Observer.Observe('next2', Format(R.Next()) + Format(R.Id));
        R.SetRange(Id, 4); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('after rolled', Format(R.Next()) + Format(R.Id));
        Observer.Observe('back', Format(R.Next(-1)) + Format(R.Id));
        Observer.Expect('next', '13');
        Observer.Expect('next2', '14');
        Observer.Expect('after rolled', '15');
        Observer.Expect('back', '-11');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_DeleteAll_Below()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', Cell(R));
        Observer.Expect('left', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_ModifyAll_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Tm, 235959.999T);
        R.ModifyAll(Note, 'hit');
        R.Reset();
        R.SetRange(Note, 'hit');
        Observer.Observe('hit', Cell(R));
        Observer.Expect('hit', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Modify_KeepsRolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Note := 'x';
        Observer.Observe('modify', Format(R.Modify()));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        Observer.Expect('modify', 'Yes');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('eq0', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('get999', GetBy(235959.999T));
        Observer.Observe('get0', GetBy(000000T));
        Observer.Observe('get12', GetBy(120000T));
        Observer.Expect('get999', '4 00:00:00');
        Observer.Expect('get0', '4 00:00:00');
        Observer.Expect('get12', '2 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Get_NoMidnightRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Id, 1); R.DeleteAll();
        Observer.Observe('get999', GetBy(235959.999T));
        Observer.Observe('get0', GetBy(000000T));
        Observer.Observe('get12', GetBy(120000T));
        Observer.Expect('get999', '4 00:00:00');
        Observer.Expect('get0', '4 00:00:00');
        Observer.Expect('get12', '2 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Fresh_Get999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        Observer.Observe('get', GetBy(235959.999T));
        Observer.Expect('get', '4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Fresh_Eq999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('cell', Cell(R));
        Observer.Observe('find', Format(R.FindFirst()) + Format(R.Id));
        Observer.Expect('cell', '4/1');
        Observer.Expect('find', 'Yes4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Fresh_Get0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        Observer.Observe('get', GetBy(000000T));
        Observer.Expect('get', '1 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Fresh_Eq0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        R.SetRange(Tm, 000000T);
        Observer.Observe('cell', Cell(R));
        Observer.Observe('find', Format(R.FindFirst()) + Format(R.Id));
        Observer.Expect('cell', '1/1');
        Observer.Expect('find', 'Yes1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_GetAfterRead_Delete()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('left', Cell(R));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('left', '5234/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_Rename_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Rename('H', R.Tm);
        Observer.Observe('rows', Rows(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        Observer.Expect('rows', '52344');
        Observer.Expect('eq999', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_InsertDuplicate_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
    begin
        Seed();
        R.Init(); R.Id := 9; R.Tm := 235959.999T;
        R.Grp := 'G';
        Observer.Observe('insert999', Format(R.Insert()));
        Observer.Observe('rows', Rows(R));
        Observer.Expect('insert999', 'No');
        Observer.Expect('rows', '15234');
        Observer.Verify();
    end;

    [Test]
    procedure TimeCodeTime_GetPosition_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time CodeTime";
        R2: Record "BV2 Time CodeTime";
        P: Text;
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        P := R.GetPosition(false);
        Observer.Observe('pos', P);
        R2.SetPosition(P);
        Observer.Observe('get', Format(R2.Find('=')) + Format(R2.Id));
        Observer.Observe('recid', Format(R.RecordId()));
        Observer.Observe('recget', Format(R2.Get(R.RecordId())) + Format(R2.Id));
        Observer.Expect('pos', 'Field4=0(G),Field1=0(12:00:00 AM)');
        Observer.Expect('get', 'Yes1');
        Observer.Expect('recid', 'BV2 Time CodeTime: G,12:00:00 AM');
        Observer.Expect('recget', 'Yes1');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "BV2 Time CodeTime";
    begin
        R.DeleteAll();
        R.Init(); R.Id := 1; R.Tm := 000000T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 2; R.Tm := 120000T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 3; R.Tm := 235959.997T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 4; R.Tm := 235959.999T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 5; R.Tm := 000000.007T; R.Grp := 'G'; R.Insert();
    end;

    local procedure Rows(var R: Record "BV2 Time CodeTime") S: Text
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id);
            until R.Next() = 0;
    end;

    local procedure Cell(var R: Record "BV2 Time CodeTime"): Text
    begin
        exit(Rows(R) + '/' + Format(R.Count()));
    end;

    local procedure GetBy(T: Time): Text
    var
        R: Record "BV2 Time CodeTime";
    begin
        if R.Get('G', T) then
            exit(Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        exit('not found');
    end;
}

table 83410 "BV2 Time TimeCode"
{
    fields { field(1; Tm; Time) { } field(2; Id; Integer) { } field(3; Note; Text[30]) { } field(4; Grp; Code[10]) { } }
    keys { key(PK; Tm, Grp) { Clustered = true; } }
}

codeunit 83407 "BV2 Time TimeCode"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TimeTimeCode_Filters_Bound999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        Observer.Observe('lt999', Cell(R));
        R.SetFilter(Tm, '<=%1', 235959.999T);
        Observer.Observe('le999', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.999T);
        Observer.Observe('gt999', Cell(R));
        R.SetFilter(Tm, '>=%1', 235959.999T);
        Observer.Observe('ge999', Cell(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetFilter(Tm, '<>%1', 235959.999T);
        Observer.Observe('ne999', Cell(R));
        Observer.Expect('lt999', '1523/4');
        Observer.Expect('le999', '15234/5');
        Observer.Expect('gt999', '/0');
        Observer.Expect('ge999', '4/1');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('ne999', '1523/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Filters_Midnight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        R.SetFilter(Tm, '<>%1', 000000T);
        Observer.Observe('ne0', Cell(R));
        R.SetFilter(Tm, '>%1', 000000T);
        Observer.Observe('gt0', Cell(R));
        R.SetFilter(Tm, '<%1', 000000T);
        Observer.Observe('lt0', Cell(R));
        R.SetFilter(Tm, '<=%1', 000000T);
        Observer.Observe('le0', Cell(R));
        Observer.Expect('eq0', '1/1');
        Observer.Expect('ne0', '5234/4');
        Observer.Expect('gt0', '5234/4');
        Observer.Expect('lt0', '/0');
        Observer.Expect('le0', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Filters_Ranges()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Tm, 000000T, 235959.999T);
        Observer.Observe('range0', Cell(R));
        R.SetRange(Tm, 120000T, 235959.999T);
        Observer.Observe('range12', Cell(R));
        R.SetFilter(Tm, '<%1', 235959.998T);
        Observer.Observe('lt998', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.997T);
        Observer.Observe('gt997', Cell(R));
        R.SetFilter(Tm, '>%1', 120000T);
        Observer.Observe('gt12', Cell(R));
        R.SetFilter(Tm, '%1|%2', 120000T, 235959.999T);
        Observer.Observe('or12_999', Cell(R));
        Observer.Expect('range0', '15234/5');
        Observer.Expect('range12', '234/3');
        Observer.Expect('lt998', '152/3');
        Observer.Expect('gt997', '4/1');
        Observer.Expect('gt12', '34/2');
        Observer.Expect('or12_999', '24/2');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Sort()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        Observer.Observe('asc', Rows(R));
        R.Ascending(false);
        Observer.Observe('desc', Rows(R));
        R.Ascending(true);
        Observer.Observe('first', Format(R.FindFirst()) + Format(R.Id));
        Observer.Observe('last', Format(R.FindLast()) + Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        Observer.Expect('asc', '15234');
        Observer.Expect('desc', '43251');
        Observer.Expect('first', 'Yes1');
        Observer.Expect('last', 'Yes4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Next_FromNoon()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Id, 2); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('next', Format(R.Next()) + Format(R.Id));
        Observer.Observe('next2', Format(R.Next()) + Format(R.Id));
        R.SetRange(Id, 4); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('after rolled', Format(R.Next()) + Format(R.Id));
        Observer.Observe('back', Format(R.Next(-1)) + Format(R.Id));
        Observer.Expect('next', '13');
        Observer.Expect('next2', '14');
        Observer.Expect('after rolled', '15');
        Observer.Expect('back', '-11');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_DeleteAll_Below()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', Cell(R));
        Observer.Expect('left', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_ModifyAll_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Tm, 235959.999T);
        R.ModifyAll(Note, 'hit');
        R.Reset();
        R.SetRange(Note, 'hit');
        Observer.Observe('hit', Cell(R));
        Observer.Expect('hit', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Modify_KeepsRolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Note := 'x';
        Observer.Observe('modify', Format(R.Modify()));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        Observer.Expect('modify', 'Yes');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('eq0', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('get999', GetBy(235959.999T));
        Observer.Observe('get0', GetBy(000000T));
        Observer.Observe('get12', GetBy(120000T));
        Observer.Expect('get999', '4 00:00:00');
        Observer.Expect('get0', '4 00:00:00');
        Observer.Expect('get12', '2 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Get_NoMidnightRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Id, 1); R.DeleteAll();
        Observer.Observe('get999', GetBy(235959.999T));
        Observer.Observe('get0', GetBy(000000T));
        Observer.Observe('get12', GetBy(120000T));
        Observer.Expect('get999', '4 00:00:00');
        Observer.Expect('get0', '4 00:00:00');
        Observer.Expect('get12', '2 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Fresh_Get999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        Observer.Observe('get', GetBy(235959.999T));
        Observer.Expect('get', '4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Fresh_Eq999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('cell', Cell(R));
        Observer.Observe('find', Format(R.FindFirst()) + Format(R.Id));
        Observer.Expect('cell', '4/1');
        Observer.Expect('find', 'Yes4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Fresh_Get0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        Observer.Observe('get', GetBy(000000T));
        Observer.Expect('get', '1 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Fresh_Eq0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        Commit();
        SelectLatestVersion();
        R.SetRange(Tm, 000000T);
        Observer.Observe('cell', Cell(R));
        Observer.Observe('find', Format(R.FindFirst()) + Format(R.Id));
        Observer.Expect('cell', '1/1');
        Observer.Expect('find', 'Yes1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_GetAfterRead_Delete()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        Observer.Observe('delete', Format(R.Delete()));
        Observer.Observe('left', Cell(R));
        Observer.Expect('delete', 'Yes');
        Observer.Expect('left', '5234/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_Rename_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Rename(R.Tm, 'H');
        Observer.Observe('rows', Rows(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        Observer.Expect('rows', '45234');
        Observer.Expect('eq999', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_InsertDuplicate_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
    begin
        Seed();
        R.Init(); R.Id := 9; R.Tm := 235959.999T;
        R.Grp := 'G';
        Observer.Observe('insert999', Format(R.Insert()));
        Observer.Observe('rows', Rows(R));
        Observer.Expect('insert999', 'No');
        Observer.Expect('rows', '15234');
        Observer.Verify();
    end;

    [Test]
    procedure TimeTimeCode_GetPosition_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time TimeCode";
        R2: Record "BV2 Time TimeCode";
        P: Text;
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        P := R.GetPosition(false);
        Observer.Observe('pos', P);
        R2.SetPosition(P);
        Observer.Observe('get', Format(R2.Find('=')) + Format(R2.Id));
        Observer.Observe('recid', Format(R.RecordId()));
        Observer.Observe('recget', Format(R2.Get(R.RecordId())) + Format(R2.Id));
        Observer.Expect('pos', 'Field1=0(12:00:00 AM),Field4=0(G)');
        Observer.Expect('get', 'Yes1');
        Observer.Expect('recid', 'BV2 Time TimeCode: 12:00:00 AM,G');
        Observer.Expect('recget', 'Yes1');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "BV2 Time TimeCode";
    begin
        R.DeleteAll();
        R.Init(); R.Id := 1; R.Tm := 000000T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 2; R.Tm := 120000T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 3; R.Tm := 235959.997T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 4; R.Tm := 235959.999T; R.Grp := 'G'; R.Insert();
        R.Init(); R.Id := 5; R.Tm := 000000.007T; R.Grp := 'G'; R.Insert();
    end;

    local procedure Rows(var R: Record "BV2 Time TimeCode") S: Text
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id);
            until R.Next() = 0;
    end;

    local procedure Cell(var R: Record "BV2 Time TimeCode"): Text
    begin
        exit(Rows(R) + '/' + Format(R.Count()));
    end;

    local procedure GetBy(T: Time): Text
    var
        R: Record "BV2 Time TimeCode";
    begin
        if R.Get(T, 'G') then
            exit(Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        exit('not found');
    end;
}

table 83411 "BV2 Time NoKey"
{
    fields { field(1; Id; Integer) { } field(2; Tm; Time) { } field(3; Note; Text[30]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 83408 "BV2 Time NoKey"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TimeNoKey_Filters_Bound999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        Observer.Observe('lt999', Cell(R));
        R.SetFilter(Tm, '<=%1', 235959.999T);
        Observer.Observe('le999', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.999T);
        Observer.Observe('gt999', Cell(R));
        R.SetFilter(Tm, '>=%1', 235959.999T);
        Observer.Observe('ge999', Cell(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetFilter(Tm, '<>%1', 235959.999T);
        Observer.Observe('ne999', Cell(R));
        Observer.Expect('lt999', '1235/4');
        Observer.Expect('le999', '12345/5');
        Observer.Expect('gt999', '/0');
        Observer.Expect('ge999', '4/1');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('ne999', '1235/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeNoKey_Filters_Midnight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        R.SetFilter(Tm, '<>%1', 000000T);
        Observer.Observe('ne0', Cell(R));
        R.SetFilter(Tm, '>%1', 000000T);
        Observer.Observe('gt0', Cell(R));
        R.SetFilter(Tm, '<%1', 000000T);
        Observer.Observe('lt0', Cell(R));
        R.SetFilter(Tm, '<=%1', 000000T);
        Observer.Observe('le0', Cell(R));
        Observer.Expect('eq0', '15/2');
        Observer.Expect('ne0', '234/3');
        Observer.Expect('gt0', '234/3');
        Observer.Expect('lt0', '/0');
        Observer.Expect('le0', '15/2');
        Observer.Verify();
    end;

    [Test]
    procedure TimeNoKey_Filters_Ranges()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetRange(Tm, 000000T, 235959.999T);
        Observer.Observe('range0', Cell(R));
        R.SetRange(Tm, 120000T, 235959.999T);
        Observer.Observe('range12', Cell(R));
        R.SetFilter(Tm, '<%1', 235959.998T);
        Observer.Observe('lt998', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.997T);
        Observer.Observe('gt997', Cell(R));
        R.SetFilter(Tm, '>%1', 120000T);
        Observer.Observe('gt12', Cell(R));
        R.SetFilter(Tm, '%1|%2', 120000T, 235959.999T);
        Observer.Observe('or12_999', Cell(R));
        Observer.Expect('range0', '12345/5');
        Observer.Expect('range12', '234/3');
        Observer.Expect('lt998', '125/3');
        Observer.Expect('gt997', '4/1');
        Observer.Expect('gt12', '34/2');
        Observer.Expect('or12_999', '24/2');
        Observer.Verify();
    end;

    [Test]
    procedure TimeNoKey_Sort()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetCurrentKey(Tm);
        Observer.Observe('asc', Rows(R));
        R.Ascending(false);
        Observer.Observe('desc', Rows(R));
        R.Ascending(true);
        Observer.Observe('first', Format(R.FindFirst()) + Format(R.Id));
        Observer.Observe('last', Format(R.FindLast()) + Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        Observer.Expect('asc', '15234');
        Observer.Expect('desc', '43251');
        Observer.Expect('first', 'Yes1');
        Observer.Expect('last', 'Yes4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeNoKey_Next_FromNoon()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetCurrentKey(Tm);
        R.SetRange(Id, 2); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('next', Format(R.Next()) + Format(R.Id));
        Observer.Observe('next2', Format(R.Next()) + Format(R.Id));
        R.SetRange(Id, 4); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('after rolled', Format(R.Next()) + Format(R.Id));
        Observer.Observe('back', Format(R.Next(-1)) + Format(R.Id));
        Observer.Expect('next', '13');
        Observer.Expect('next2', '14');
        Observer.Expect('after rolled', '15');
        Observer.Expect('back', '-11');
        Observer.Verify();
    end;

    [Test]
    procedure TimeNoKey_DeleteAll_Below()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', Cell(R));
        Observer.Expect('left', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeNoKey_ModifyAll_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetRange(Tm, 235959.999T);
        R.ModifyAll(Note, 'hit');
        R.Reset();
        R.SetRange(Note, 'hit');
        Observer.Observe('hit', Cell(R));
        Observer.Expect('hit', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeNoKey_Modify_KeepsRolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time NoKey";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Note := 'x';
        Observer.Observe('modify', Format(R.Modify()));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        Observer.Expect('modify', 'Yes');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('eq0', '15/2');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "BV2 Time NoKey";
    begin
        R.DeleteAll();
        R.Init(); R.Id := 1; R.Tm := 000000T; R.Insert();
        R.Init(); R.Id := 2; R.Tm := 120000T; R.Insert();
        R.Init(); R.Id := 3; R.Tm := 235959.997T; R.Insert();
        R.Init(); R.Id := 4; R.Tm := 235959.999T; R.Insert();
        R.Init(); R.Id := 5; R.Tm := 000000.001T; R.Insert();
    end;

    local procedure Rows(var R: Record "BV2 Time NoKey") S: Text
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id);
            until R.Next() = 0;
    end;

    local procedure Cell(var R: Record "BV2 Time NoKey"): Text
    begin
        exit(Rows(R) + '/' + Format(R.Count()));
    end;

}

table 83412 "BV2 Time Second Composite"
{
    fields { field(1; Id; Integer) { } field(2; Tm; Time) { } field(3; Note; Text[30]) { } }
    keys { key(PK; Id) { Clustered = true; } key(TmId; Tm, Id) { } }
}

codeunit 83409 "BV2 Time Composite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TimeComposite_Filters_Bound999()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        Observer.Observe('lt999', Cell(R));
        R.SetFilter(Tm, '<=%1', 235959.999T);
        Observer.Observe('le999', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.999T);
        Observer.Observe('gt999', Cell(R));
        R.SetFilter(Tm, '>=%1', 235959.999T);
        Observer.Observe('ge999', Cell(R));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetFilter(Tm, '<>%1', 235959.999T);
        Observer.Observe('ne999', Cell(R));
        Observer.Expect('lt999', '1235/4');
        Observer.Expect('le999', '12345/5');
        Observer.Expect('gt999', '/0');
        Observer.Expect('ge999', '4/1');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('ne999', '1235/4');
        Observer.Verify();
    end;

    [Test]
    procedure TimeComposite_Filters_Midnight()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        R.SetFilter(Tm, '<>%1', 000000T);
        Observer.Observe('ne0', Cell(R));
        R.SetFilter(Tm, '>%1', 000000T);
        Observer.Observe('gt0', Cell(R));
        R.SetFilter(Tm, '<%1', 000000T);
        Observer.Observe('lt0', Cell(R));
        R.SetFilter(Tm, '<=%1', 000000T);
        Observer.Observe('le0', Cell(R));
        Observer.Expect('eq0', '15/2');
        Observer.Expect('ne0', '234/3');
        Observer.Expect('gt0', '234/3');
        Observer.Expect('lt0', '/0');
        Observer.Expect('le0', '15/2');
        Observer.Verify();
    end;

    [Test]
    procedure TimeComposite_Filters_Ranges()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetRange(Tm, 000000T, 235959.999T);
        Observer.Observe('range0', Cell(R));
        R.SetRange(Tm, 120000T, 235959.999T);
        Observer.Observe('range12', Cell(R));
        R.SetFilter(Tm, '<%1', 235959.998T);
        Observer.Observe('lt998', Cell(R));
        R.SetFilter(Tm, '>%1', 235959.997T);
        Observer.Observe('gt997', Cell(R));
        R.SetFilter(Tm, '>%1', 120000T);
        Observer.Observe('gt12', Cell(R));
        R.SetFilter(Tm, '%1|%2', 120000T, 235959.999T);
        Observer.Observe('or12_999', Cell(R));
        Observer.Expect('range0', '12345/5');
        Observer.Expect('range12', '234/3');
        Observer.Expect('lt998', '125/3');
        Observer.Expect('gt997', '4/1');
        Observer.Expect('gt12', '34/2');
        Observer.Expect('or12_999', '24/2');
        Observer.Verify();
    end;

    [Test]
    procedure TimeComposite_Sort()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetCurrentKey(Tm);
        Observer.Observe('asc', Rows(R));
        R.Ascending(false);
        Observer.Observe('desc', Rows(R));
        R.Ascending(true);
        Observer.Observe('first', Format(R.FindFirst()) + Format(R.Id));
        Observer.Observe('last', Format(R.FindLast()) + Format(R.Id) + ' ' + Format(R.Tm, 0, 9));
        Observer.Expect('asc', '15234');
        Observer.Expect('desc', '43251');
        Observer.Expect('first', 'Yes1');
        Observer.Expect('last', 'Yes4 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TimeComposite_Next_FromNoon()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetCurrentKey(Tm);
        R.SetRange(Id, 2); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('next', Format(R.Next()) + Format(R.Id));
        Observer.Observe('next2', Format(R.Next()) + Format(R.Id));
        R.SetRange(Id, 4); R.FindFirst(); R.SetRange(Id);
        Observer.Observe('after rolled', Format(R.Next()) + Format(R.Id));
        Observer.Observe('back', Format(R.Next(-1)) + Format(R.Id));
        Observer.Expect('next', '13');
        Observer.Expect('next2', '14');
        Observer.Expect('after rolled', '15');
        Observer.Expect('back', '-11');
        Observer.Verify();
    end;

    [Test]
    procedure TimeComposite_DeleteAll_Below()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetFilter(Tm, '<%1', 235959.999T);
        R.DeleteAll();
        R.Reset();
        Observer.Observe('left', Cell(R));
        Observer.Expect('left', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeComposite_ModifyAll_Rolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetRange(Tm, 235959.999T);
        R.ModifyAll(Note, 'hit');
        R.Reset();
        R.SetRange(Note, 'hit');
        Observer.Observe('hit', Cell(R));
        Observer.Expect('hit', '4/1');
        Observer.Verify();
    end;

    [Test]
    procedure TimeComposite_Modify_KeepsRolled()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BV2 Time Second Composite";
    begin
        Seed();
        R.SetRange(Id, 4); R.FindFirst(); R.Reset();
        R.Note := 'x';
        Observer.Observe('modify', Format(R.Modify()));
        R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Cell(R));
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Cell(R));
        Observer.Expect('modify', 'Yes');
        Observer.Expect('eq999', '4/1');
        Observer.Expect('eq0', '15/2');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "BV2 Time Second Composite";
    begin
        R.DeleteAll();
        R.Init(); R.Id := 1; R.Tm := 000000T; R.Insert();
        R.Init(); R.Id := 2; R.Tm := 120000T; R.Insert();
        R.Init(); R.Id := 3; R.Tm := 235959.997T; R.Insert();
        R.Init(); R.Id := 4; R.Tm := 235959.999T; R.Insert();
        R.Init(); R.Id := 5; R.Tm := 000000.001T; R.Insert();
    end;

    local procedure Rows(var R: Record "BV2 Time Second Composite") S: Text
    begin
        if R.FindSet() then
            repeat
                S += Format(R.Id);
            until R.Next() = 0;
    end;

    local procedure Cell(var R: Record "BV2 Time Second Composite"): Text
    begin
        exit(Rows(R) + '/' + Format(R.Count()));
    end;

}

codeunit 83453 "BV2 Time Arithmetic"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Got: Text;

    [Test]
    procedure TimeArithmetic()
    var
        Observer: Codeunit "Probe Observer";
        T: Time;
    begin
        T := 235959.999T;
        Observer.Observe('plus1_format', Fmt(1));
        Observer.Observe('plus1000', Fmt(1000));
        Observer.Observe('sum_998_1', Sum());
        Observer.Expect('plus1_format', '00:00:00');
        Observer.Expect('plus1000', '00:00:00.999');
        Observer.Expect('sum_998_1', '23:59:59.999 Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TimeStoredByPlus()
    var
        Observer: Codeunit "Probe Observer";
        T: Time;
        R: Record "BV2 Time Second Composite";
    begin
        R.DeleteAll();
        T := 235959.998T;
        R.Id := 1; R.Tm := T + 1; R.Insert();
        T := 120000T;
        R.Id := 2; R.Tm := T; R.Insert();
        Clear(R); R.SetRange(Tm, 235959.999T);
        Observer.Observe('eq999', Format(R.Count()));
        R.SetRange(Tm, 000000T);
        Observer.Observe('eq0', Format(R.Count()));
        R.Reset(); R.SetCurrentKey(Tm); R.FindLast();
        Observer.Observe('last', Format(R.Id));
        Observer.Expect('eq999', '1');
        Observer.Expect('eq0', '0');
        Observer.Expect('last', '1');
        Observer.Verify();
    end;

    local procedure Fmt(Ms: Integer): Text
    begin
        ClearLastError();
        if TryAdd(Ms) then
            exit(Got);
        exit('ERR ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryAdd(Ms: Integer)
    var
        T: Time;
    begin
        T := 235959.999T;
        T := T + Ms;
        Got := Format(T, 0, 9);
    end;

    local procedure Sum(): Text
    var
        T: Time;
    begin
        T := 235959.998T;
        T := T + 1;
        exit(Format(T, 0, 9) + ' ' + Format(T = 235959.999T));
    end;
}
