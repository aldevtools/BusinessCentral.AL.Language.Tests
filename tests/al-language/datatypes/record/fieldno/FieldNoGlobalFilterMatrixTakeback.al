// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects see FieldNoGlobalFilterMatrixObjects.al
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilter.al and FieldNoGlobalFilterForms.al measured
//   FieldNo of a variable while another variable of the table holds a filter in filter group 1 for one reader, one setter
//   and a few filter forms. This file measures the shapes next to them as a matrix: a filter in group 1 that another variable took back (replaced, cleared, reset), read by the setter in group 0 and in group 1, by a fresh variable and by the taker.
//   Every cell reads, on the setter, the reader and a fresh variable, FieldNo of nine fields (Id, Qty, Qty2, Qty3, Name, a
//   FlowField, a FlowFilter, a Code field, an Enum field), TableName, TableCaption, FieldName and FieldCaption, in the current
//   group and with the group set to 1, and GetFilters of group 1 and 0 (the filter exists and where it is).
// Facts: in every cell FieldNo is 1,2,3,4,5,11,12,6,13 in every group and for every state of the variable; the held filter
//   shows in GetFilters of group 1 on every variable of the table.
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so
//   each cell has its own table (and its own page).
// BC versions: 27, 28, 29 (the standalone cells passed on local 27.5, 28.5 and 29.0 containers; the corpus CI measures them again)

codeunit 74607 "REC FNM Takeback"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldNo_TakeBack_SetRangeNoArgs_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 01";
        Tk: Record "REC FNM Row 01";
        Fresh: Record "REC FNM Row 01";
        Rd: Record "REC FNM Row 01";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 01/REC FNM Row 01/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 01/REC FNM Row 01/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(1);
        Tk.SetRange(Qty);
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 01/REC FNM Row 01/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 01/REC FNM Row 01/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 01/REC FNM Row 01/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_SetRangeReplace_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 02";
        Tk: Record "REC FNM Row 02";
        Fresh: Record "REC FNM Row 02";
        Rd: Record "REC FNM Row 02";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 02/REC FNM Row 02/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 02/REC FNM Row 02/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(1);
        Tk.SetRange(Qty, 7, 9);
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 02/REC FNM Row 02/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 7..9;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 02/REC FNM Row 02/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 7..9;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 02/REC FNM Row 02/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 7..9;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_SetFilterEmpty_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 03";
        Tk: Record "REC FNM Row 03";
        Fresh: Record "REC FNM Row 03";
        Rd: Record "REC FNM Row 03";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 03/REC FNM Row 03/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 03/REC FNM Row 03/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(1);
        Tk.SetFilter(Qty, '');
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 03/REC FNM Row 03/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 03/REC FNM Row 03/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 03/REC FNM Row 03/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_SetViewEmpty_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 04";
        Tk: Record "REC FNM Row 04";
        Fresh: Record "REC FNM Row 04";
        Rd: Record "REC FNM Row 04";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 04/REC FNM Row 04/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 04/REC FNM Row 04/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(1);
        Tk.SetView('');
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 04/REC FNM Row 04/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 04/REC FNM Row 04/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 04/REC FNM Row 04/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_ResetInGroup1_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 05";
        Tk: Record "REC FNM Row 05";
        Fresh: Record "REC FNM Row 05";
        Rd: Record "REC FNM Row 05";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 05/REC FNM Row 05/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 05/REC FNM Row 05/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(1);
        Tk.Reset();
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 05/REC FNM Row 05/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 05/REC FNM Row 05/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 05/REC FNM Row 05/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_SetterItself_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 06";
        Tk: Record "REC FNM Row 06";
        Fresh: Record "REC FNM Row 06";
        Rd: Record "REC FNM Row 06";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 06/REC FNM Row 06/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 06/REC FNM Row 06/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        S.FilterGroup(1);
        S.SetRange(Qty);
        S.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 06/REC FNM Row 06/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 06/REC FNM Row 06/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 06/REC FNM Row 06/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_OtherFieldRange_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 07";
        Tk: Record "REC FNM Row 07";
        Fresh: Record "REC FNM Row 07";
        Rd: Record "REC FNM Row 07";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 07/REC FNM Row 07/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 07/REC FNM Row 07/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(1);
        Tk.SetRange(Qty2, 1, 2);
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 07/REC FNM Row 07/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 07/REC FNM Row 07/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 07/REC FNM Row 07/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_Group0Clear_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 08";
        Tk: Record "REC FNM Row 08";
        Fresh: Record "REC FNM Row 08";
        Rd: Record "REC FNM Row 08";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 08/REC FNM Row 08/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 08/REC FNM Row 08/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(0);
        Tk.SetRange(Qty);
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 08/REC FNM Row 08/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 08/REC FNM Row 08/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 08/REC FNM Row 08/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_ResetGroup0_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 09";
        Tk: Record "REC FNM Row 09";
        Fresh: Record "REC FNM Row 09";
        Rd: Record "REC FNM Row 09";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 09/REC FNM Row 09/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 09/REC FNM Row 09/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(0);
        Tk.Reset();
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 09/REC FNM Row 09/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 09/REC FNM Row 09/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 09/REC FNM Row 09/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_ClearAllFilterGroups_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 10";
        Tk: Record "REC FNM Row 10";
        Fresh: Record "REC FNM Row 10";
        Rd: Record "REC FNM Row 10";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 10/REC FNM Row 10/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 10/REC FNM Row 10/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        Tk.FilterGroup(1);
        Tk.FilterGroup(-1); Tk.SetRange(Qty); Tk.FilterGroup(1);
        Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 10/REC FNM Row 10/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S1');
        L := '';
        g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 10/REC FNM Row 10/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F1');
        L := '';
        g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 10/REC FNM Row 10/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'T1');
        L := '';
        S.FilterGroup(1); L += 'S.FieldNo in 1=' + Format(S.FieldNo(Qty)) + ';'; S.FilterGroup(0);

        Assert.AreEqual('S.FieldNo in 1=2;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_TakeBack_ThenSetAgainByOther_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 11";
        Tk: Record "REC FNM Row 11";
        Fresh: Record "REC FNM Row 11";
        Rd: Record "REC FNM Row 11";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        Tk.FilterGroup(1); Tk.SetRange(Qty); Tk.SetRange(Qty, 7, 9); Tk.FilterGroup(0);
        g := S.FilterGroup();
        L += 'S1[g' + Format(g) + ']='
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
        L += 'S1[in1]='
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
        Assert.AreEqual('S1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 11/REC FNM Row 11/Qty/Qty;S1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 7..9;GF0=;', L, 'S1');
        L := ''; g := Fresh.FilterGroup();
        L += 'F1[g' + Format(g) + ']='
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
        L += 'F1[in1]='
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
        Assert.AreEqual('F1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 11/REC FNM Row 11/Qty/Qty;F1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 7..9;GF0=;', L, 'F1');
        L := ''; g := Tk.FilterGroup();
        L += 'T1[g' + Format(g) + ']='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En))
            + ' ' + Tk.TableName() + '/'
            + Tk.TableCaption() + '/'
            + Tk.FieldName(Qty) + '/'
            + Tk.FieldCaption(Qty) + ';';
        Tk.FilterGroup(1);
        L += 'T1[in1]='
            + Format(Tk.FieldNo(Id)) + ','
            + Format(Tk.FieldNo(Qty)) + ','
            + Format(Tk.FieldNo(Qty2)) + ','
            + Format(Tk.FieldNo(Qty3)) + ','
            + Format(Tk.FieldNo(Name)) + ','
            + Format(Tk.FieldNo(Cnt)) + ','
            + Format(Tk.FieldNo(FlowF)) + ','
            + Format(Tk.FieldNo(Cd)) + ','
            + Format(Tk.FieldNo(En)) + ';';
        L += 'GF1=' + Tk.GetFilters() + ';';
        Tk.FilterGroup(g);
        L += 'GF0=' + Tk.GetFilters() + ';';
        Assert.AreEqual('T1[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 11/REC FNM Row 11/Qty/Qty;T1[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 7..9;GF0=;', L, 'T1');
        L := '';

    end;
}
