// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects see FieldNoGlobalFilterMatrixObjects.al
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilter.al and FieldNoGlobalFilterForms.al measured
//   FieldNo of a variable while another variable of the table holds a filter in filter group 1 for one reader, one setter
//   and a few filter forms. This file measures the shapes next to them as a matrix: the reader states: fresh, in group 1 or 2 before or after the setter, with an own group 0 or group 1 filter, positioned by FindFirst, FindSet or Get, with SetCurrentKey, MarkedOnly, SetAutoCalcFields, Ascending(false), ReadIsolation, LockTable, temporary, by var, and a RecordRef of the setter.
//   Every cell reads, on the setter, the reader and a fresh variable, FieldNo of nine fields (Id, Qty, Qty2, Qty3, Name, a
//   FlowField, a FlowFilter, a Code field, an Enum field), TableName, TableCaption, FieldName and FieldCaption, in the current
//   group and with the group set to 1, and GetFilters of group 1 and 0 (the filter exists and where it is).
// Facts: in every cell FieldNo is 1,2,3,4,5,11,12,6,13 in every group and for every state of the variable; the held filter
//   shows in GetFilters of group 1 on every variable of the table.
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so
//   each cell has its own table (and its own page).
// BC versions: 27, 28, 29 (the standalone cells passed on local 27.5, 28.5 and 29.0 containers; the corpus CI measures them again)

codeunit 74617 "REC FNM Readers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldNo_Reader_Fresh_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 52";
        Rd: Record "REC FNM Row 52";
        Fresh: Record "REC FNM Row 52";
        n: Integer;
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 52/REC FNM Row 52/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 52/REC FNM Row 52/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 52/REC FNM Row 52/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_InGroup1_BeforeSetter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 53";
        Rd: Record "REC FNM Row 53";
        Fresh: Record "REC FNM Row 53";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.FilterGroup(1);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 53/REC FNM Row 53/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g1]=1,2,3,4,5,11,12,6,13 REC FNM Row 53/REC FNM Row 53/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=Qty: 3..5;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 53/REC FNM Row 53/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_InGroup2_BeforeSetter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 54";
        Rd: Record "REC FNM Row 54";
        Fresh: Record "REC FNM Row 54";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.FilterGroup(2);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 54/REC FNM Row 54/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g2]=1,2,3,4,5,11,12,6,13 REC FNM Row 54/REC FNM Row 54/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 54/REC FNM Row 54/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_InGroup1_Stays_AfterSetter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 55";
        Rd: Record "REC FNM Row 55";
        Fresh: Record "REC FNM Row 55";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        
        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        Rd.FilterGroup(1);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 55/REC FNM Row 55/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g1]=1,2,3,4,5,11,12,6,13 REC FNM Row 55/REC FNM Row 55/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=Qty: 3..5;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 55/REC FNM Row 55/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_InGroup2_Stays_AfterSetter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 56";
        Rd: Record "REC FNM Row 56";
        Fresh: Record "REC FNM Row 56";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        
        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        Rd.FilterGroup(2);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 56/REC FNM Row 56/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g2]=1,2,3,4,5,11,12,6,13 REC FNM Row 56/REC FNM Row 56/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 56/REC FNM Row 56/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_OtherInGroup2_ThenGroup1Set_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 57";
        Rd: Record "REC FNM Row 57";
        Fresh: Record "REC FNM Row 57";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.FilterGroup(2); Rd.SetRange(Qty2, 7); Rd.FilterGroup(0);
        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        Rd.FilterGroup(2);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 57/REC FNM Row 57/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g2]=1,2,3,4,5,11,12,6,13 REC FNM Row 57/REC FNM Row 57/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=Qty2: 7;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 57/REC FNM Row 57/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_OtherInGroup2_ThenGroup1Set_Group0_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 58";
        Rd: Record "REC FNM Row 58";
        Fresh: Record "REC FNM Row 58";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.FilterGroup(2); Rd.SetRange(Qty2, 7); Rd.FilterGroup(0);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 58/REC FNM Row 58/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 58/REC FNM Row 58/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 58/REC FNM Row 58/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_OwnGroup0Filter_SameField_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 59";
        Rd: Record "REC FNM Row 59";
        Fresh: Record "REC FNM Row 59";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.SetRange(Qty, 1, 2);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 59/REC FNM Row 59/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 59/REC FNM Row 59/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=Qty: 1..2;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 59/REC FNM Row 59/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_OwnGroup0Filter_OtherField_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 60";
        Rd: Record "REC FNM Row 60";
        Fresh: Record "REC FNM Row 60";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.SetRange(Qty2, 1, 2);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 60/REC FNM Row 60/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 60/REC FNM Row 60/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=Qty2: 1..2;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 60/REC FNM Row 60/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_OwnGroup1Filter_OtherField_FirstSetter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 61";
        Rd: Record "REC FNM Row 61";
        Fresh: Record "REC FNM Row 61";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.FilterGroup(1); Rd.SetRange(Qty2, 1, 2); Rd.FilterGroup(0);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 61/REC FNM Row 61/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 61/REC FNM Row 61/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 61/REC FNM Row 61/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_OwnGroup0_Reset_AfterSetter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 62";
        Rd: Record "REC FNM Row 62";
        Fresh: Record "REC FNM Row 62";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.SetRange(Qty, 1, 2);
        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        Rd.Reset();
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 62/REC FNM Row 62/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 62/REC FNM Row 62/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 62/REC FNM Row 62/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Positioned_FindFirst_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 63";
        Rd: Record "REC FNM Row 63";
        Fresh: Record "REC FNM Row 63";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.DeleteAll();
        for n := 1 to 5 do begin Rd.Init(); Rd.Id := n; Rd.Qty := 4; Rd.Insert(); end; Rd.Reset();
        Rd.FindFirst();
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 63/REC FNM Row 63/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 63/REC FNM Row 63/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 63/REC FNM Row 63/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Positioned_FindSet_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 64";
        Rd: Record "REC FNM Row 64";
        Fresh: Record "REC FNM Row 64";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.DeleteAll();
        for n := 1 to 5 do begin Rd.Init(); Rd.Id := n; Rd.Qty := 4; Rd.Insert(); end; Rd.Reset();
        Rd.FindSet();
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 64/REC FNM Row 64/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 64/REC FNM Row 64/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 64/REC FNM Row 64/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Positioned_Get_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 65";
        Rd: Record "REC FNM Row 65";
        Fresh: Record "REC FNM Row 65";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.DeleteAll();
        for n := 1 to 5 do begin Rd.Init(); Rd.Id := n; Rd.Qty := 4; Rd.Insert(); end; Rd.Reset();
        Rd.Get(3);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 65/REC FNM Row 65/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 65/REC FNM Row 65/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 65/REC FNM Row 65/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Positioned_FindFirst_ThenFindLast_After_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 66";
        Rd: Record "REC FNM Row 66";
        Fresh: Record "REC FNM Row 66";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.DeleteAll();
        for n := 1 to 5 do begin Rd.Init(); Rd.Id := n; Rd.Qty := 4; Rd.Insert(); end; Rd.Reset();
        Rd.FindFirst();
        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        if Rd.FindLast() then L += 'FindLast ok;' else L += 'FindLast no;';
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
        Assert.AreEqual('FindLast ok;S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 66/REC FNM Row 66/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 66/REC FNM Row 66/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 66/REC FNM Row 66/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Positioned_ThenReset_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 67";
        Rd: Record "REC FNM Row 67";
        Fresh: Record "REC FNM Row 67";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.DeleteAll();
        for n := 1 to 5 do begin Rd.Init(); Rd.Id := n; Rd.Qty := 4; Rd.Insert(); end; Rd.Reset();
        Rd.FindFirst();
        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        Rd.Reset();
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 67/REC FNM Row 67/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 67/REC FNM Row 67/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 67/REC FNM Row 67/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_SetCurrentKey_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 68";
        Rd: Record "REC FNM Row 68";
        Fresh: Record "REC FNM Row 68";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.SetCurrentKey(Qty);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 68/REC FNM Row 68/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 68/REC FNM Row 68/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 68/REC FNM Row 68/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_MarkedOnly_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 69";
        Rd: Record "REC FNM Row 69";
        Fresh: Record "REC FNM Row 69";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.MarkedOnly(true);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 69/REC FNM Row 69/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 69/REC FNM Row 69/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Marked: Yes, Qty: 3..5;GF0=Marked: Yes;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 69/REC FNM Row 69/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_SetAutoCalcFields_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 70";
        Rd: Record "REC FNM Row 70";
        Fresh: Record "REC FNM Row 70";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.SetAutoCalcFields(Cnt);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 70/REC FNM Row 70/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 70/REC FNM Row 70/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 70/REC FNM Row 70/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Descending_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 71";
        Rd: Record "REC FNM Row 71";
        Fresh: Record "REC FNM Row 71";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.Ascending(false);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 71/REC FNM Row 71/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 71/REC FNM Row 71/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 71/REC FNM Row 71/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_ReadIsolation_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 72";
        Rd: Record "REC FNM Row 72";
        Fresh: Record "REC FNM Row 72";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.ReadIsolation := IsolationLevel::ReadUncommitted;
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 72/REC FNM Row 72/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 72/REC FNM Row 72/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 72/REC FNM Row 72/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_LockTable_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 73";
        Rd: Record "REC FNM Row 73";
        Fresh: Record "REC FNM Row 73";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.LockTable();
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 73/REC FNM Row 73/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 73/REC FNM Row 73/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 73/REC FNM Row 73/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Temporary_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 74";
        Rd: Record "REC FNM Row 74" temporary;
        Fresh: Record "REC FNM Row 74";
        n: Integer;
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 74/REC FNM Row 74/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 74/REC FNM Row 74/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 74/REC FNM Row 74/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_Temporary_Own_Group1_Filter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 75";
        Rd: Record "REC FNM Row 75" temporary;
        Fresh: Record "REC FNM Row 75";
        n: Integer;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        Rd.FilterGroup(1); Rd.SetRange(Qty2, 1); Rd.FilterGroup(0);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 75/REC FNM Row 75/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 75/REC FNM Row 75/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 75/REC FNM Row 75/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_SetterIsTemporary_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 76" temporary;
        Rd: Record "REC FNM Row 76";
        Fresh: Record "REC FNM Row 76";
        n: Integer;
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 76/REC FNM Row 76/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := ''; g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 76/REC FNM Row 76/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 76/REC FNM Row 76/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    local procedure ByVarFieldNo(var R: Record "REC FNM Row 77"): Integer
    begin
        exit(R.FieldNo(Qty));
    end;

    [Test]
    procedure FieldNo_Reader_ByVarProcedure_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 77";
        Rd: Record "REC FNM Row 77";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        L += 'byvar=' + Format(ByVarFieldNo(Rd)) + ',' + Format(ByVarFieldNo(S)) + ';';
        g := Rd.FilterGroup();
        L += 'R0[g' + Format(g) + ']='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En))
            + ' ' + Rd.TableName() + '/'
            + Rd.TableCaption() + '/'
            + Rd.FieldName(Qty) + '/'
            + Rd.FieldCaption(Qty) + ';';
        Rd.FilterGroup(1);
        L += 'R0[in1]='
            + Format(Rd.FieldNo(Id)) + ','
            + Format(Rd.FieldNo(Qty)) + ','
            + Format(Rd.FieldNo(Qty2)) + ','
            + Format(Rd.FieldNo(Qty3)) + ','
            + Format(Rd.FieldNo(Name)) + ','
            + Format(Rd.FieldNo(Cnt)) + ','
            + Format(Rd.FieldNo(FlowF)) + ','
            + Format(Rd.FieldNo(Cd)) + ','
            + Format(Rd.FieldNo(En)) + ';';
        L += 'GF1=' + Rd.GetFilters() + ';';
        Rd.FilterGroup(g);
        L += 'GF0=' + Rd.GetFilters() + ';';
        Assert.AreEqual('byvar=2,2;R0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 77/REC FNM Row 77/Qty/Qty;R0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'R0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Reader_RecordRefOfSetter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 78";
        RR: RecordRef;
        FR: FieldRef;
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        RR.GetTable(S);
        FR := RR.Field(2);
        L += 'RR.Field(2)=' + FR.Name + ',' + Format(FR.Number) + ',' + Format(RR.FieldExist(2)) + ';';
        RR.FilterGroup(1); L += 'RR.GF1=' + RR.GetFilters() + ';'; RR.FilterGroup(0);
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
        Assert.AreEqual('RR.Field(2)=Qty,2,Yes;RR.GF1=Qty: 3..5;S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 78/REC FNM Row 78/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
        L := '';

    end;
}
