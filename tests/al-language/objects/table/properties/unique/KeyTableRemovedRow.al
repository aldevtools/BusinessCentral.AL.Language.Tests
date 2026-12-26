// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-obsoletestate-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-key-virtual-table
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 74781-74788 (LT KRR ...), helper codeunit 74789, test codeunit 74790
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 10802, pull request 10835): the row a key with ObsoleteState = Removed has in the Key virtual table, column by
//   column, and the column "No." of every key. KeyRefActiveDisabledKeyMore.al (KeyTable_OwnTables) pins only that the row exists (Key,
//   Enabled = Yes) and one "No." value; this file reads every column for the Removed key in more places and with more properties
//   around it. RecordRef.KeyCount and the field names of KeyIndex(1 .. KeyCount) are read for comparison.
//   Measured on 27.5, 28.5 and 29.0 on a local BC; the readings are asserted verbatim and the three versions agree on all of them
//   (27 has no columns "Key name" and "Source App ID"). The final values are those of this pull request's CI run.
//   Findings:
//     A Removed key has a row with the columns filled as for a live key: Key = its fields, Enabled = Yes, MaintainSQLIndex = Yes,
//       MaintainSIFTIndex = No, Clustered = No, Unique = No, SumIndexFields and SQLIndex empty, ObsoleteState = Removed (integer 2),
//       ObsoleteReason = the declared reason, TableName = the table. Key name = the declared key name (28 and later). Pending is 1.
//     "No." is the declaration number of the key and counts the Removed key: Id 1, the Removed key at its position, the live keys
//       after it one higher than their KeyIndex, and $systemId last. KeyIndex lists the live keys only, so it has fewer entries
//       than the table has rows: "No." and the KeyIndex number agree only before the first Removed key. Get(table, n) finds every
//       row 1 .. rows and none for 0 and rows + 1. This holds for a Removed key in the middle, right after the primary key, last,
//       two next to each other (reasons kept apart) and two with a live key between them; on a field that is Removed or live.
//     The properties of a Removed key are reported as declared: Unique = Yes, Clustered = Yes (and then the primary key says No),
//       SumIndexFields = Amount with MaintainSIFTIndex = Yes (a live key with SumIndexFields reads the same), and with
//       MaintainSIFTIndex = false and MaintainSqlIndex = false both columns say No.
//     A key with Enabled = false has Enabled = No and MaintainSQLIndex = No, also when it is Removed (the Removed key before it keeps
//       Yes). A Pending key has Enabled = Yes and ObsoleteState = Pending, and only the live and Pending keys are in KeyIndex.
//     The $systemId row: Key and SQLIndex = $systemId, Unique = Yes, Key name = $systemId. Source App ID of every row of a table is
//       the same value and not the null GUID.
//     A Removed key cannot be the primary key: declared first, the compiler refuses it (AL0691, AL0693), so "Removed first" is the
//       first key after the primary key (table 74782).
// Tables, keys in declaration order (R = ObsoleteState Removed): 74781 Mid: PK, KeyA, R, KeyB. 74782 First: PK, R, KeyA. 74783 Last: PK,
//   KeyA, R on a live field. 74784 Two Adjacent: PK, R, R, KeyC. 74785 Two Apart: PK, R, KeyB, R, KeyD. 74786 Props: PK, R Unique,
//   R SumIndexFields, R SumIndexFields with both Maintain properties false, a live key with SumIndexFields. 74787 Clustered: PK, R with
//   Clustered = true, KeyB. 74788 Disabled: PK, a disabled key, R, a disabled R, a Pending key, a live key.
// Reading of a table, prefix <p>: <p>_keycount, <p>_keyindex (the field names of every KeyIndex, with Active), <p>_rows (rows of the
//   Key table for the table), <p>_row<j> (row j in the order the Key table returns them, which is "No." ascending: every column, see
//   helper codeunit 74789; Obs = ObsoleteState as text and as its integer; TblNo = whether TableNo is the number of the table),
//   <p>_get (Get(table, n) for n = 0 .. rows + 1: the key text, or no row), and from BC 28 <p>_keynames (the column "Key name" of
//   every row) and <p>_apps (per row whether Source App ID is null, same as the first row, or other).
//   Not measured: a table extension that adds a key and marks it Removed in a later version is not possible inside one app.
// BC versions: 27, 28, 29 by CI
table 74781 "LT KRR Mid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Gone; Integer)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
        field(4; Fb; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(KeyA; Fa) { }
        key(RemovedKey; Gone)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
        key(KeyB; Fb) { }
    }
}

// The Removed key is the first key after the primary key. Declared before the primary key it would be the primary key, and the
// compiler refuses that (AL0691, AL0693).
table 74782 "LT KRR First"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Gone; Integer)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RemovedKey; Gone)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
        key(KeyA; Fa) { }
    }
}

// The Removed key is the last one, on a field that is not Removed.
table 74783 "LT KRR Last"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Fb; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(KeyA; Fa) { }
        key(RemovedKey; Fb)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
    }
}

// Two Removed keys next to each other.
table 74784 "LT KRR Two Adjacent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Fb; Integer) { }
        field(4; Fc; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RemovedOne; Fa)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed one';
            ObsoleteTag = '1.0';
        }
        key(RemovedTwo; Fb)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed two';
            ObsoleteTag = '2.0';
        }
        key(KeyC; Fc) { }
    }
}

// Two Removed keys with a live key between them and one after.
table 74785 "LT KRR Two Apart"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Fb; Integer) { }
        field(4; Fc; Integer) { }
        field(5; Fd; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RemovedOne; Fa)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed one';
            ObsoleteTag = '1.0';
        }
        key(KeyB; Fb) { }
        key(RemovedTwo; Fc)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed two';
            ObsoleteTag = '2.0';
        }
        key(KeyD; Fd) { }
    }
}

// Removed keys with Unique, SumIndexFields and the two Maintain properties; a live key with SumIndexFields is the control.
table 74786 "LT KRR Props"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Fb; Integer) { }
        field(4; Fc; Integer) { }
        field(5; Fd; Integer) { }
        field(6; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RemovedUnique; Fa)
        {
            Unique = true;
            ObsoleteState = Removed;
            ObsoleteReason = 'removed unique';
            ObsoleteTag = '1.0';
        }
        key(RemovedSum; Fb)
        {
            SumIndexFields = Amount;
            ObsoleteState = Removed;
            ObsoleteReason = 'removed sum';
            ObsoleteTag = '1.0';
        }
        key(RemovedNoMaintain; Fc)
        {
            SumIndexFields = Amount;
            MaintainSIFTIndex = false;
            MaintainSqlIndex = false;
            ObsoleteState = Removed;
            ObsoleteReason = 'removed no maintain';
            ObsoleteTag = '1.0';
        }
        key(LiveSum; Fd) { SumIndexFields = Amount; }
    }
}

// A Removed key with Clustered = true, declared after the primary key.
table 74787 "LT KRR Clustered"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Fb; Integer) { }
    }

    keys
    {
        key(PK; Id) { }
        key(RemovedClustered; Fa)
        {
            Clustered = true;
            ObsoleteState = Removed;
            ObsoleteReason = 'removed clustered';
            ObsoleteTag = '1.0';
        }
        key(KeyB; Fb) { }
    }
}

// A disabled key before a Removed key, a Removed key that is also disabled, a Pending key and a live key.
table 74788 "LT KRR Disabled"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Fa; Integer) { }
        field(3; Fb; Integer) { }
        field(4; Fc; Integer) { }
        field(5; Fd; Integer) { }
        field(6; Fe; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(OffKey; Fa) { Enabled = false; }
        key(RemovedKey; Fb)
        {
            ObsoleteState = Removed;
            ObsoleteReason = 'removed in fixture';
            ObsoleteTag = '1.0';
        }
        key(RemovedOffKey; Fc)
        {
            Enabled = false;
            ObsoleteState = Removed;
            ObsoleteReason = 'removed and disabled';
            ObsoleteTag = '1.0';
        }
        key(PendingKey; Fd)
        {
            ObsoleteState = Pending;
            ObsoleteReason = 'pending in fixture';
            ObsoleteTag = '1.0';
        }
        key(LiveKey; Fe) { }
    }
}

// Plain helper, no state: reads the Key virtual table and the KeyRefs of one table.
codeunit 74789 "LT KRR Key Reader"
{
    [TryFunction]
    local procedure TryKeyIndexNames(var RR: RecordRef; var Result: Text)
    var
        KR: KeyRef;
        FR: FieldRef;
        i: Integer;
        j: Integer;
    begin
        Result := '';
        for i := 1 to RR.KeyCount() do begin
            KR := RR.KeyIndex(i);
            Result += '[' + Format(i) + ':';
            for j := 1 to KR.FieldCount() do begin
                FR := KR.FieldIndex(j);
                if j > 1 then
                    Result += ',';
                Result += FR.Name();
            end;
            Result += ' active=' + Format(KR.Active()) + ']';
        end;
    end;

    local procedure RowText(var KeyRow: Record "Key"; TableNo: Integer): Text
    var
        Reading: Text;
    begin
        Reading :=
            'No=' + Format(KeyRow."No.") +
            ' Key=' + KeyRow."Key" +
            ' Sum=' + KeyRow.SumIndexFields +
            ' SQL=' + KeyRow.SQLIndex +
            ' En=' + Format(KeyRow.Enabled) +
            ' MSql=' + Format(KeyRow.MaintainSQLIndex) +
            ' MSift=' + Format(KeyRow.MaintainSIFTIndex) +
            ' Clu=' + Format(KeyRow.Clustered) +
            ' Obs=' + Format(KeyRow.ObsoleteState) + '/' + Format(KeyRow.ObsoleteState, 0, 2) +
            ' Reason=' + KeyRow.ObsoleteReason +
            ' Uniq=' + Format(KeyRow.Unique) +
            ' Tbl=' + KeyRow.TableName +
            ' TblNo=' + Format(KeyRow.TableNo = TableNo);
        exit(Reading);
    end;

#if BC28PLUS
    // The columns "Key name" and "Source App ID" (BC 28 and later): the names of all rows in order, and per row whether the
    // Source App ID is null, equal to the one of the first row, or other.
    local procedure ObserveNamesAndApps(var Observer: Codeunit "Probe Observer"; var KeyRow: Record "Key"; Prefix: Text)
    var
        FirstApp: Guid;
        Names: Text;
        Apps: Text;
    begin
        if not KeyRow.FindSet() then
            exit;
        FirstApp := KeyRow."Source App ID";
        repeat
            Names += '[' + KeyRow."Key name" + ']';
            if IsNullGuid(KeyRow."Source App ID") then
                Apps += '[null]'
            else
                if KeyRow."Source App ID" = FirstApp then
                    Apps += '[same]'
                else
                    Apps += '[other]';
        until KeyRow.Next() = 0;
        Observer.Observe(Prefix + '_keynames', Names);
        Observer.Observe(Prefix + '_apps', Apps);
    end;
#endif

    procedure ObserveTable(var Observer: Codeunit "Probe Observer"; TableNo: Integer; Prefix: Text)
    var
        RR: RecordRef;
        KeyRow: Record "Key";
        Rows: Integer;
        Got: Text;
        n: Integer;
        Names: Text;
    begin
        ClearLastError();
        RR.Open(TableNo);
        Observer.Observe(Prefix + '_keycount', Format(RR.KeyCount()));
        if TryKeyIndexNames(RR, Names) then
            Observer.Observe(Prefix + '_keyindex', Names)
        else
            Observer.ObserveError(Prefix + '_keyindex');
        RR.Close();

        KeyRow.SetRange(TableNo, TableNo);
        Observer.Observe(Prefix + '_rows', Format(KeyRow.Count()));
        if KeyRow.FindSet() then
            repeat
                Rows += 1;
                Observer.Observe(Prefix + '_row' + Format(Rows), RowText(KeyRow, TableNo));
            until KeyRow.Next() = 0;

        Got := '';
        for n := 0 to Rows + 1 do begin
            Clear(KeyRow);
            if KeyRow.Get(TableNo, n) then
                Got += '[' + Format(n) + '=' + KeyRow."Key" + ']'
            else
                Got += '[' + Format(n) + ' none]';
        end;
        Observer.Observe(Prefix + '_get', Got);
#if BC28PLUS
        Clear(KeyRow);
        KeyRow.SetRange(TableNo, TableNo);
        ObserveNamesAndApps(Observer, KeyRow, Prefix);
#endif
    end;
}

codeunit 74790 "LT KRR Key Table Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Reader: Codeunit "LT KRR Key Reader";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure RemovedKey_Middle()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR Mid", 'mid');
        Observer.Expect('mid_keycount', '4');
        Observer.Expect('mid_keyindex', '[1:Id active=Yes][2:Fa active=Yes][3:Fb active=Yes][4:$systemId active=Yes]');
        Observer.Expect('mid_rows', '5');
        Observer.Expect('mid_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=No/0 Reason= Uniq=No Tbl=LT KRR Mid TblNo=Yes');
        Observer.Expect('mid_row2', 'No=2 Key=Fa Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Mid TblNo=Yes');
        Observer.Expect('mid_row3', 'No=3 Key=Gone Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed in fixture Uniq=No Tbl=LT KRR Mid TblNo=Yes');
        Observer.Expect('mid_row4', 'No=4 Key=Fb Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Mid TblNo=Yes');
        Observer.Expect('mid_row5', 'No=5 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR Mid TblNo=Yes');
        Observer.Expect('mid_get', '[0 none][1=Id][2=Fa][3=Gone][4=Fb][5=$systemId][6 none]');
#if BC28PLUS
        Observer.Expect('mid_keynames', '[PK][KeyA][RemovedKey][KeyB][$systemId]');
        Observer.Expect('mid_apps', '[same][same][same][same][same]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RemovedKey_First()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR First", 'first');
        Observer.Expect('first_keycount', '3');
        Observer.Expect('first_keyindex', '[1:Id active=Yes][2:Fa active=Yes][3:$systemId active=Yes]');
        Observer.Expect('first_rows', '4');
        Observer.Expect('first_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=No/0 Reason= Uniq=No Tbl=LT KRR First TblNo=Yes');
        Observer.Expect('first_row2', 'No=2 Key=Gone Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed in fixture Uniq=No Tbl=LT KRR First TblNo=Yes');
        Observer.Expect('first_row3', 'No=3 Key=Fa Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR First TblNo=Yes');
        Observer.Expect('first_row4', 'No=4 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR First TblNo=Yes');
        Observer.Expect('first_get', '[0 none][1=Id][2=Gone][3=Fa][4=$systemId][5 none]');
#if BC28PLUS
        Observer.Expect('first_keynames', '[PK][RemovedKey][KeyA][$systemId]');
        Observer.Expect('first_apps', '[same][same][same][same]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RemovedKey_Last_OnLiveField()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR Last", 'last');
        Observer.Expect('last_keycount', '3');
        Observer.Expect('last_keyindex', '[1:Id active=Yes][2:Fa active=Yes][3:$systemId active=Yes]');
        Observer.Expect('last_rows', '4');
        Observer.Expect('last_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=No/0 Reason= Uniq=No Tbl=LT KRR Last TblNo=Yes');
        Observer.Expect('last_row2', 'No=2 Key=Fa Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Last TblNo=Yes');
        Observer.Expect('last_row3', 'No=3 Key=Fb Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed in fixture Uniq=No Tbl=LT KRR Last TblNo=Yes');
        Observer.Expect('last_row4', 'No=4 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR Last TblNo=Yes');
        Observer.Expect('last_get', '[0 none][1=Id][2=Fa][3=Fb][4=$systemId][5 none]');
#if BC28PLUS
        Observer.Expect('last_keynames', '[PK][KeyA][RemovedKey][$systemId]');
        Observer.Expect('last_apps', '[same][same][same][same]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RemovedKeys_TwoAdjacent()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR Two Adjacent", 'twoadj');
        Observer.Expect('twoadj_keycount', '3');
        Observer.Expect('twoadj_keyindex', '[1:Id active=Yes][2:Fc active=Yes][3:$systemId active=Yes]');
        Observer.Expect('twoadj_rows', '5');
        Observer.Expect('twoadj_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=No/0 Reason= Uniq=No Tbl=LT KRR Two Adjacent TblNo=Yes');
        Observer.Expect('twoadj_row2', 'No=2 Key=Fa Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed one Uniq=No Tbl=LT KRR Two Adjacent TblNo=Yes');
        Observer.Expect('twoadj_row3', 'No=3 Key=Fb Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed two Uniq=No Tbl=LT KRR Two Adjacent TblNo=Yes');
        Observer.Expect('twoadj_row4', 'No=4 Key=Fc Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Two Adjacent TblNo=Yes');
        Observer.Expect('twoadj_row5', 'No=5 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR Two Adjacent TblNo=Yes');
        Observer.Expect('twoadj_get', '[0 none][1=Id][2=Fa][3=Fb][4=Fc][5=$systemId][6 none]');
#if BC28PLUS
        Observer.Expect('twoadj_keynames', '[PK][RemovedOne][RemovedTwo][KeyC][$systemId]');
        Observer.Expect('twoadj_apps', '[same][same][same][same][same]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RemovedKeys_TwoApart()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR Two Apart", 'twoapart');
        Observer.Expect('twoapart_keycount', '4');
        Observer.Expect('twoapart_keyindex', '[1:Id active=Yes][2:Fb active=Yes][3:Fd active=Yes][4:$systemId active=Yes]');
        Observer.Expect('twoapart_rows', '6');
        Observer.Expect('twoapart_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=No/0 Reason= Uniq=No Tbl=LT KRR Two Apart TblNo=Yes');
        Observer.Expect('twoapart_row2', 'No=2 Key=Fa Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed one Uniq=No Tbl=LT KRR Two Apart TblNo=Yes');
        Observer.Expect('twoapart_row3', 'No=3 Key=Fb Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Two Apart TblNo=Yes');
        Observer.Expect('twoapart_row4', 'No=4 Key=Fc Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed two Uniq=No Tbl=LT KRR Two Apart TblNo=Yes');
        Observer.Expect('twoapart_row5', 'No=5 Key=Fd Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Two Apart TblNo=Yes');
        Observer.Expect('twoapart_row6', 'No=6 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR Two Apart TblNo=Yes');
        Observer.Expect('twoapart_get', '[0 none][1=Id][2=Fa][3=Fb][4=Fc][5=Fd][6=$systemId][7 none]');
#if BC28PLUS
        Observer.Expect('twoapart_keynames', '[PK][RemovedOne][KeyB][RemovedTwo][KeyD][$systemId]');
        Observer.Expect('twoapart_apps', '[same][same][same][same][same][same]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RemovedKey_UniqueSumMaintain()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR Props", 'props');
        Observer.Expect('props_keycount', '3');
        Observer.Expect('props_keyindex', '[1:Id active=Yes][2:Fd active=Yes][3:$systemId active=Yes]');
        Observer.Expect('props_rows', '6');
        Observer.Expect('props_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=No/0 Reason= Uniq=No Tbl=LT KRR Props TblNo=Yes');
        Observer.Expect('props_row2', 'No=2 Key=Fa Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed unique Uniq=Yes Tbl=LT KRR Props TblNo=Yes');
        Observer.Expect('props_row3', 'No=3 Key=Fb Sum=Amount SQL= En=Yes MSql=Yes MSift=Yes Clu=No Obs=Removed/2 Reason=removed sum Uniq=No Tbl=LT KRR Props TblNo=Yes');
        Observer.Expect('props_row4', 'No=4 Key=Fc Sum=Amount SQL= En=Yes MSql=No MSift=No Clu=No Obs=Removed/2 Reason=removed no maintain Uniq=No Tbl=LT KRR Props TblNo=Yes');
        Observer.Expect('props_row5', 'No=5 Key=Fd Sum=Amount SQL= En=Yes MSql=Yes MSift=Yes Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Props TblNo=Yes');
        Observer.Expect('props_row6', 'No=6 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR Props TblNo=Yes');
        Observer.Expect('props_get', '[0 none][1=Id][2=Fa][3=Fb][4=Fc][5=Fd][6=$systemId][7 none]');
#if BC28PLUS
        Observer.Expect('props_keynames', '[PK][RemovedUnique][RemovedSum][RemovedNoMaintain][LiveSum][$systemId]');
        Observer.Expect('props_apps', '[same][same][same][same][same][same]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RemovedKey_Clustered()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR Clustered", 'clustered');
        Observer.Expect('clustered_keycount', '3');
        Observer.Expect('clustered_keyindex', '[1:Id active=Yes][2:Fb active=Yes][3:$systemId active=Yes]');
        Observer.Expect('clustered_rows', '4');
        Observer.Expect('clustered_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Clustered TblNo=Yes');
        Observer.Expect('clustered_row2', 'No=2 Key=Fa Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=Removed/2 Reason=removed clustered Uniq=No Tbl=LT KRR Clustered TblNo=Yes');
        Observer.Expect('clustered_row3', 'No=3 Key=Fb Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Clustered TblNo=Yes');
        Observer.Expect('clustered_row4', 'No=4 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR Clustered TblNo=Yes');
        Observer.Expect('clustered_get', '[0 none][1=Id][2=Fa][3=Fb][4=$systemId][5 none]');
#if BC28PLUS
        Observer.Expect('clustered_keynames', '[PK][RemovedClustered][KeyB][$systemId]');
        Observer.Expect('clustered_apps', '[same][same][same][same]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RemovedKey_NextToDisabledAndPending()
    begin
        Reader.ObserveTable(Observer, Database::"LT KRR Disabled", 'disabled');
        Observer.Expect('disabled_keycount', '5');
        Observer.Expect('disabled_keyindex', '[1:Id active=Yes][2:Fa active=No][3:Fd active=Yes][4:Fe active=Yes][5:$systemId active=Yes]');
        Observer.Expect('disabled_rows', '7');
        Observer.Expect('disabled_row1', 'No=1 Key=Id Sum= SQL= En=Yes MSql=Yes MSift=No Clu=Yes Obs=No/0 Reason= Uniq=No Tbl=LT KRR Disabled TblNo=Yes');
        Observer.Expect('disabled_row2', 'No=2 Key=Fa Sum= SQL= En=No MSql=No MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Disabled TblNo=Yes');
        Observer.Expect('disabled_row3', 'No=3 Key=Fb Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Removed/2 Reason=removed in fixture Uniq=No Tbl=LT KRR Disabled TblNo=Yes');
        Observer.Expect('disabled_row4', 'No=4 Key=Fc Sum= SQL= En=No MSql=No MSift=No Clu=No Obs=Removed/2 Reason=removed and disabled Uniq=No Tbl=LT KRR Disabled TblNo=Yes');
        Observer.Expect('disabled_row5', 'No=5 Key=Fd Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=Pending/1 Reason=pending in fixture Uniq=No Tbl=LT KRR Disabled TblNo=Yes');
        Observer.Expect('disabled_row6', 'No=6 Key=Fe Sum= SQL= En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=No Tbl=LT KRR Disabled TblNo=Yes');
        Observer.Expect('disabled_row7', 'No=7 Key=$systemId Sum= SQL=$systemId En=Yes MSql=Yes MSift=No Clu=No Obs=No/0 Reason= Uniq=Yes Tbl=LT KRR Disabled TblNo=Yes');
        Observer.Expect('disabled_get', '[0 none][1=Id][2=Fa][3=Fb][4=Fc][5=Fd][6=Fe][7=$systemId][8 none]');
#if BC28PLUS
        Observer.Expect('disabled_keynames', '[PK][OffKey][RemovedKey][RemovedOffKey][PendingKey][LiveKey][$systemId]');
        Observer.Expect('disabled_apps', '[same][same][same][same][same][same][same]');
#endif
        Observer.Verify();
    end;
}
