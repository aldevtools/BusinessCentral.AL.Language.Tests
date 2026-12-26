// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects see FieldNoGlobalFilterMatrixObjects.al
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilter.al and FieldNoGlobalFilterForms.al measured
//   FieldNo of a variable while another variable of the table holds a filter in filter group 1 for one reader, one setter
//   and a few filter forms. This file measures the shapes next to them as a matrix: the setter forms (SetRange, SetFilter with one range, a disjunction, ranges, parameters, SetView, 1 to 3 filtered fields, a Integer FlowField, a FlowFilter, FieldRef.SetRange and SetFilter and RecordRef.SetView through a RecordRef) and the filter group (0, 1, 2, 3) of the setter.
//   Every cell reads, on the setter, the reader and a fresh variable, FieldNo of nine fields (Id, Qty, Qty2, Qty3, Name, a
//   FlowField, a FlowFilter, a Code field, an Enum field), TableName, TableCaption, FieldName and FieldCaption, in the current
//   group and with the group set to 1, and GetFilters of group 1 and 0 (the filter exists and where it is).
// Facts: in every cell FieldNo is 1,2,3,4,5,11,12,6,13 in every group and for every state of the variable; the held filter
//   shows in GetFilters of group 1 on every variable of the table.
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so
//   each cell has its own table (and its own page).
// BC versions: 27, 28, 29 (the standalone cells passed on local 27.5, 28.5 and 29.0 containers; the corpus CI measures them again)

codeunit 74608 "REC FNM Setters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldNo_Setter_SetRange_One_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 12";
        Fresh: Record "REC FNM Row 12";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 12/REC FNM Row 12/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 12/REC FNM Row 12/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_SetRange_Two_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 13";
        Fresh: Record "REC FNM Row 13";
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 13/REC FNM Row 13/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 13/REC FNM Row 13/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_SetFilter_GE_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 14";
        Fresh: Record "REC FNM Row 14";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Qty, '>=3');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 14/REC FNM Row 14/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 14/REC FNM Row 14/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_SetFilter_Disjunction_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 15";
        Fresh: Record "REC FNM Row 15";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Qty, '1|3');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 15/REC FNM Row 15/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1|3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 15/REC FNM Row 15/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1|3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_SetFilter_Ranges_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 16";
        Fresh: Record "REC FNM Row 16";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Qty, '1..2|5..7');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 16/REC FNM Row 16/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1..2|5..7;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 16/REC FNM Row 16/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1..2|5..7;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_SetFilter_NotEqual_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 17";
        Fresh: Record "REC FNM Row 17";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Qty, '<>0');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 17/REC FNM Row 17/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: <>0;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 17/REC FNM Row 17/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: <>0;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_SetFilter_Param_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 18";
        Fresh: Record "REC FNM Row 18";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Qty, '%1|%2', 3, 4);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 18/REC FNM Row 18/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3|4;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 18/REC FNM Row 18/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3|4;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Two_SetRange_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 19";
        Fresh: Record "REC FNM Row 19";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5); S.SetRange(Qty2, 1, 2);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 19/REC FNM Row 19/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 19/REC FNM Row 19/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Two_SetFilter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 20";
        Fresh: Record "REC FNM Row 20";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Qty, '>=3'); S.SetFilter(Qty2, '1|2');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 20/REC FNM Row 20/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3, Qty2: 1|2;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 20/REC FNM Row 20/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3, Qty2: 1|2;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Three_SetRange_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 21";
        Fresh: Record "REC FNM Row 21";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5); S.SetRange(Qty2, 1, 2); S.SetRange(Qty3, 7);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 21/REC FNM Row 21/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2, Qty3: 7;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 21/REC FNM Row 21/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2, Qty3: 7;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Three_Mixed_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 22";
        Fresh: Record "REC FNM Row 22";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5); S.SetFilter(Qty2, '1|2'); S.SetRange(Id, 1, 9);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 22/REC FNM Row 22/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Id: 1..9, Qty: 3..5, Qty2: 1|2;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 22/REC FNM Row 22/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Id: 1..9, Qty: 3..5, Qty2: 1|2;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Two_TwoVariables_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 23";
        S2: Record "REC FNM Row 23";
        Fresh: Record "REC FNM Row 23";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
        S2.FilterGroup(1);
        S2.SetRange(Qty2, 1, 2);
        S2.FilterGroup(0);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 23/REC FNM Row 23/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'S0');
        L := ''; g := S2.FilterGroup();
        L += 'S2[g' + Format(g) + ']='
            + Format(S2.FieldNo(Id)) + ','
            + Format(S2.FieldNo(Qty)) + ','
            + Format(S2.FieldNo(Qty2)) + ','
            + Format(S2.FieldNo(Qty3)) + ','
            + Format(S2.FieldNo(Name)) + ','
            + Format(S2.FieldNo(Cnt)) + ','
            + Format(S2.FieldNo(FlowF)) + ','
            + Format(S2.FieldNo(Cd)) + ','
            + Format(S2.FieldNo(En))
            + ' ' + S2.TableName() + '/'
            + S2.TableCaption() + '/'
            + S2.FieldName(Qty) + '/'
            + S2.FieldCaption(Qty) + ';';
        S2.FilterGroup(1);
        L += 'S2[in1]='
            + Format(S2.FieldNo(Id)) + ','
            + Format(S2.FieldNo(Qty)) + ','
            + Format(S2.FieldNo(Qty2)) + ','
            + Format(S2.FieldNo(Qty3)) + ','
            + Format(S2.FieldNo(Name)) + ','
            + Format(S2.FieldNo(Cnt)) + ','
            + Format(S2.FieldNo(FlowF)) + ','
            + Format(S2.FieldNo(Cd)) + ','
            + Format(S2.FieldNo(En)) + ';';
        L += 'GF1=' + S2.GetFilters() + ';';
        S2.FilterGroup(g);
        L += 'GF0=' + S2.GetFilters() + ';';
        Assert.AreEqual('S2[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 23/REC FNM Row 23/Qty/Qty;S2[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'S2');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 23/REC FNM Row 23/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Group2_Only_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 24";
        Fresh: Record "REC FNM Row 24";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(2);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 24/REC FNM Row 24/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 24/REC FNM Row 24/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Group0_Only_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 25";
        Fresh: Record "REC FNM Row 25";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(0);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 25/REC FNM Row 25/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=Qty: 3..5;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 25/REC FNM Row 25/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_Group3_Only_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 26";
        Fresh: Record "REC FNM Row 26";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(3);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 26/REC FNM Row 26/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 26/REC FNM Row 26/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_SetView_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 27";
        Fresh: Record "REC FNM Row 27";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetView('WHERE(Qty=FILTER(3..5),Qty2=FILTER(1|2))');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 27/REC FNM Row 27/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1|2;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 27/REC FNM Row 27/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1|2;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_FlowField_SetFilter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 28";
        Fresh: Record "REC FNM Row 28";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Cnt, '>=1');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 28/REC FNM Row 28/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Cnt: >=1;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 28/REC FNM Row 28/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Cnt: >=1;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_FlowField_SetRange_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 29";
        Fresh: Record "REC FNM Row 29";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Cnt, 1, 3);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 29/REC FNM Row 29/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Cnt: 1..3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 29/REC FNM Row 29/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Cnt: 1..3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_FlowFilter_SetRange_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 30";
        Fresh: Record "REC FNM Row 30";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(FlowF, 3);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 30/REC FNM Row 30/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=FlowF: 3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 30/REC FNM Row 30/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=FlowF: 3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_FlowFilter_SetFilter_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 31";
        Fresh: Record "REC FNM Row 31";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(FlowF, '1|3');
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 31/REC FNM Row 31/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=FlowF: 1|3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 31/REC FNM Row 31/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=FlowF: 1|3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_FlowField_And_Qty_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 32";
        Fresh: Record "REC FNM Row 32";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Cnt, '>=1'); S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 32/REC FNM Row 32/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Cnt: >=1;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 32/REC FNM Row 32/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Cnt: >=1;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_FlowFilter_And_Qty_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 33";
        Fresh: Record "REC FNM Row 33";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(FlowF, 3); S.SetRange(Qty, 3, 5);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 33/REC FNM Row 33/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, FlowF: 3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 33/REC FNM Row 33/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, FlowF: 3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Setter_KeyField_Qty_Mixed_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 34";
        Fresh: Record "REC FNM Row 34";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Id, 1); S.SetRange(Qty, 3);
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
        Assert.AreEqual('S0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 34/REC FNM Row 34/Qty/Qty;S0[in1]=1,2,3,4,5,11,12,6,13;GF1=Id: 1, Qty: 3;GF0=;', L, 'S0');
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 34/REC FNM Row 34/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Id: 1, Qty: 3;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_FieldRef_SetRange_One_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 35";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 35");
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetRange(3);
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 35/REC FNM Row 35/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_FieldRef_SetRange_Two_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 36";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 36");
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetRange(3, 5);
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 36/REC FNM Row 36/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_FieldRef_SetFilter_GE_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 37";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 37");
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetFilter('>=3');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 37/REC FNM Row 37/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_FieldRef_SetFilter_Disjunction_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 38";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 38");
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetFilter('1|3');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 38/REC FNM Row 38/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1|3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_FieldRef_Two_Fields_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 39";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 39");
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetRange(3, 5); FR2 := RR.Field(3); FR2.SetRange(1, 2);
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 39/REC FNM Row 39/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_FieldRef_FlowField_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 40";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 40");
        RR.FilterGroup(1);
        FR := RR.Field(11); FR.SetFilter('>=1');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 40/REC FNM Row 40/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Cnt: >=1;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_FieldRef_FlowFilter_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 41";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 41");
        RR.FilterGroup(1);
        FR := RR.Field(12); FR.SetRange(3);
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 41/REC FNM Row 41/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=FlowF: 3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_RecordRef_SetView_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 42";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 42");
        RR.FilterGroup(1);
        RR.SetView('WHERE(Qty=FILTER(3..5))');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 42/REC FNM Row 42/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_RecordRef_SetView_Two_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 43";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 43");
        RR.FilterGroup(1);
        RR.SetView('WHERE(Qty=FILTER(3..5),Qty2=FILTER(1|2))');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 43/REC FNM Row 43/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1|2;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_TempRR_FieldRef_SetRange_One_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 44";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 44", true);
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetRange(3);
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 44/REC FNM Row 44/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_TempRR_FieldRef_SetRange_Two_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 45";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 45", true);
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetRange(3, 5);
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 45/REC FNM Row 45/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_TempRR_FieldRef_SetFilter_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 46";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 46", true);
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetFilter('>=3');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 46/REC FNM Row 46/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_TempRR_FieldRef_SetFilter_Disjunction_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 47";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 47", true);
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetFilter('1|3');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 47/REC FNM Row 47/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1|3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_TempRR_SetView_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 48";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 48", true);
        RR.FilterGroup(1);
        RR.SetView('WHERE(Qty=FILTER(>=3))');
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 48/REC FNM Row 48/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;

    [Test]
    procedure FieldNo_TempRR_Two_Fields_ReturnsFieldNumbers()
    var
        RR: RecordRef;
        FR: FieldRef;
        FR2: FieldRef;
        Fresh: Record "REC FNM Row 49";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        RR.Open(Database::"REC FNM Row 49", true);
        RR.FilterGroup(1);
        FR := RR.Field(2); FR.SetRange(3, 5); FR2 := RR.Field(3); FR2.SetRange(1, 2);
        RR.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 49/REC FNM Row 49/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'F0');
        L := '';
        RR.Close();

    end;
}
