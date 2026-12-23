// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects see FieldNoGlobalFilterMatrixObjects.al
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilter.al and FieldNoGlobalFilterForms.al measured
//   FieldNo of a variable while another variable of the table holds a filter in filter group 1 for one reader, one setter
//   and a few filter forms. This file measures the shapes next to them as a matrix: a TEMPORARY RecordRef that sets a filter in group 1 (FieldRef.SetRange, SetFilter, SetView, two fields), read by a fresh Record variable and by the RecordRef.
//   Every cell reads, on the setter, the reader and a fresh variable, FieldNo of nine fields (Id, Qty, Qty2, Qty3, Name, a
//   FlowField, a FlowFilter, a Code field, an Enum field), TableName, TableCaption, FieldName and FieldCaption, in the current
//   group and with the group set to 1, and GetFilters of group 1 and 0 (the filter exists and where it is).
// Facts: in every cell FieldNo is 1,2,3,4,5,11,12,6,13 in every group and for every state of the variable; the held filter
//   shows in GetFilters of group 1 on every variable of the table.
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so
//   each cell has its own table (and its own page).
// BC versions: 27, 28, 29 (the standalone cells passed on local 27.5, 28.5 and 29.0 containers; the corpus CI measures them again)

codeunit 74609 "REC FNM Temp RecRef"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldNo_TempRR_ReaderIsTheRecordRef_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        Fresh: Record "REC FNM Row 50";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 50", true);
        RR.FilterGroup(1); FR := RR.Field(2); FR.SetRange(3); RR.FilterGroup(0);
        L += 'RR.Field(2).Name=' + RR.Field(2).Name + ';RR.FieldCount=' + Format(RR.FieldCount) + ';RR.Name=' + RR.Name + ';';
        RR.FilterGroup(1); L += 'RR.GetFilters g1=' + RR.GetFilters() + ';'; RR.FilterGroup(0);
        g := Fresh.FilterGroup();
        L += 'F0[g' + Format(g) + ']='
            + Format(Fresh.FieldNo(Id)) + ','
            + Format(Fresh.FieldNo(Qty)) + ','
            + Format(Fresh.FieldNo(Qty2)) + ','
            + Format(Fresh.FieldNo(Qty3)) + ','
            + Format(Fresh.FieldNo(Name)) + ','
            + Format(Fresh.FieldNo(Cnt)) + ','
            + Format(Fresh.FieldNo(FlowF)) + ','
            + Format(Fresh.FieldNo(Cd)) + ','
            + Format(Fresh.FieldNo(En))
            + ' ' + Fresh.TableName() + '/'
            + Fresh.TableCaption() + '/'
            + Fresh.FieldName(Qty) + '/'
            + Fresh.FieldCaption(Qty) + ';';
        Fresh.FilterGroup(1);
        L += 'F0[in1]='
            + Format(Fresh.FieldNo(Id)) + ','
            + Format(Fresh.FieldNo(Qty)) + ','
            + Format(Fresh.FieldNo(Qty2)) + ','
            + Format(Fresh.FieldNo(Qty3)) + ','
            + Format(Fresh.FieldNo(Name)) + ','
            + Format(Fresh.FieldNo(Cnt)) + ','
            + Format(Fresh.FieldNo(FlowF)) + ','
            + Format(Fresh.FieldNo(Cd)) + ','
            + Format(Fresh.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh.GetFilters() + ';';
        Fresh.FilterGroup(g);
        L += 'GF0=' + Fresh.GetFilters() + ';';
        Assert.AreEqual('RR.Field(2).Name=Qty;RR.FieldCount=14;RR.Name=REC FNM Row 50;RR.GetFilters g1=Qty: 3;F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 50/REC FNM Row 50/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_TempRR_ThenRecordSetsItsOwn_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        S: Record "REC FNM Row 51";
        Fresh: Record "REC FNM Row 51";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 51", true);
        RR.FilterGroup(1); FR := RR.Field(2); FR.SetRange(3); RR.FilterGroup(0);
        S.FilterGroup(1);
        S.SetRange(Qty2, 1, 2);
        S.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S0[g' + Format(g) + ']='
            + Format(S.FieldNo(Id)) + ','
            + Format(S.FieldNo(Qty)) + ','
            + Format(S.FieldNo(Qty2)) + ','
            + Format(S.FieldNo(Qty3)) + ','
            + Format(S.FieldNo(Name)) + ','
            + Format(S.FieldNo(Cnt)) + ','
            + Format(S.FieldNo(FlowF)) + ','
            + Format(S.FieldNo(Cd)) + ','
            + Format(S.FieldNo(En))
            + ' ' + S.TableName() + '/'
            + S.TableCaption() + '/'
            + S.FieldName(Qty) + '/'
            + S.FieldCaption(Qty) + ';';
        S.FilterGroup(1);
        L += 'S0[in1]='
            + Format(S.FieldNo(Id)) + ','
            + Format(S.FieldNo(Qty)) + ','
            + Format(S.FieldNo(Qty2)) + ','
            + Format(S.FieldNo(Qty3)) + ','
            + Format(S.FieldNo(Name)) + ','
            + Format(S.FieldNo(Cnt)) + ','
            + Format(S.FieldNo(FlowF)) + ','
            + Format(S.FieldNo(Cd)) + ','
            + Format(S.FieldNo(En)) + ';';
        L += 'GF1=' + S.GetFilters() + ';';
        S.FilterGroup(g);
        L += 'GF0=' + S.GetFilters() + ';';
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 51/REC FNM Row 51/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3, Qty2: 1..2;GF0=;', L, 'S0');
        L := ''; g := Fresh.FilterGroup();
        L += 'F0[g' + Format(g) + ']='
            + Format(Fresh.FieldNo(Id)) + ','
            + Format(Fresh.FieldNo(Qty)) + ','
            + Format(Fresh.FieldNo(Qty2)) + ','
            + Format(Fresh.FieldNo(Qty3)) + ','
            + Format(Fresh.FieldNo(Name)) + ','
            + Format(Fresh.FieldNo(Cnt)) + ','
            + Format(Fresh.FieldNo(FlowF)) + ','
            + Format(Fresh.FieldNo(Cd)) + ','
            + Format(Fresh.FieldNo(En))
            + ' ' + Fresh.TableName() + '/'
            + Fresh.TableCaption() + '/'
            + Fresh.FieldName(Qty) + '/'
            + Fresh.FieldCaption(Qty) + ';';
        Fresh.FilterGroup(1);
        L += 'F0[in1]='
            + Format(Fresh.FieldNo(Id)) + ','
            + Format(Fresh.FieldNo(Qty)) + ','
            + Format(Fresh.FieldNo(Qty2)) + ','
            + Format(Fresh.FieldNo(Qty3)) + ','
            + Format(Fresh.FieldNo(Name)) + ','
            + Format(Fresh.FieldNo(Cnt)) + ','
            + Format(Fresh.FieldNo(FlowF)) + ','
            + Format(Fresh.FieldNo(Cd)) + ','
            + Format(Fresh.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh.GetFilters() + ';';
        Fresh.FilterGroup(g);
        L += 'GF0=' + Fresh.GetFilters() + ';';
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 51/REC FNM Row 51/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3, Qty2: 1..2;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;
}
