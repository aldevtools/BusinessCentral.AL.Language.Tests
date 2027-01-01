// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects see FieldNoGlobalFilterMatrixObjects.al
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilter.al and FieldNoGlobalFilterForms.al measured
//   FieldNo of a variable while another variable of the table holds a filter in filter group 1 for one reader, one setter
//   and a few filter forms. This file measures the shapes next to them as a matrix: the field type of the group 1 filter (Text with a wildcard, a range and 200 characters, Code, Decimal, Date, Boolean, Option, Enum, a table extension field, two fields of different types).
//   Every cell reads, on the setter, the reader and a fresh variable, FieldNo of nine fields (Id, Qty, Qty2, Qty3, Name, a
//   FlowField, a FlowFilter, a Code field, an Enum field), TableName, TableCaption, FieldName and FieldCaption, in the current
//   group and with the group set to 1, and GetFilters of group 1 and 0 (the filter exists and where it is).
// Facts: in every cell FieldNo is 1,2,3,4,5,11,12,6,13 in every group and for every state of the variable; the held filter
//   shows in GetFilters of group 1 on every variable of the table.
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so
//   each cell has its own table (and its own page).
// BC versions: 27, 28, 29 (the standalone cells passed on local 27.5, 28.5 and 29.0 containers; the corpus CI measures them again)

codeunit 74618 "REC FNM Types"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldNo_Type_Text_Wildcard_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 79";
        Fresh: Record "REC FNM Row 79";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(Name, 'A*');
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 79/REC FNM Row 79/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Name: A*;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Text_Range_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 80";
        Fresh: Record "REC FNM Row 80";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Name, 'A', 'C');
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 80/REC FNM Row 80/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Name: A..C;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Text_Long200_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 81";
        Fresh: Record "REC FNM Row 81";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetFilter(LongTxt, 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA');
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 81/REC FNM Row 81/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=LongTxt: AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Code_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 82";
        Fresh: Record "REC FNM Row 82";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Cd, 'A', 'C');
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 82/REC FNM Row 82/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Cd: A..C;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Decimal_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 83";
        Fresh: Record "REC FNM Row 83";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Dec, 1.5, 2.5);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 83/REC FNM Row 83/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Dec: 1.5..2.5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Date_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 84";
        Fresh: Record "REC FNM Row 84";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Dt, 20240101D, 20241231D);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 84/REC FNM Row 84/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Dt: 01/01/24..12/31/24;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Boolean_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 85";
        Fresh: Record "REC FNM Row 85";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Flag, true);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 85/REC FNM Row 85/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Flag: Yes;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Option_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 86";
        Fresh: Record "REC FNM Row 86";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Opt, S.Opt::B);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 86/REC FNM Row 86/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Opt: B;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Enum_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 87";
        Fresh: Record "REC FNM Row 87";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(En, "REC FNM Enum"::Two);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 87/REC FNM Row 87/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=En: Two;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Integer_And_Text_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 88";
        Fresh: Record "REC FNM Row 88";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5); S.SetFilter(Name, 'A*');
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 88/REC FNM Row 88/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Name: A*;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_Integer_And_Decimal_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 89";
        Fresh: Record "REC FNM Row 89";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5); S.SetRange(Dec, 1.5, 2.5);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 89/REC FNM Row 89/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Dec: 1.5..2.5;GF0=;', L, 'F0');
        L := '';

    end;

    [Test]
    procedure FieldNo_Type_ExtensionField_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 90";
        Fresh: Record "REC FNM Row 90";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(ExtQty, 3, 5);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 90/REC FNM Row 90/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=ExtQty: 3..5;GF0=;', L, 'F0');
        L := '';
        L += 'ExtQty=' + Format(Fresh.FieldNo(ExtQty)) + ';';

        Assert.AreEqual('ExtQty=70000;', L, 'tail');
    end;

    [Test]
    procedure FieldNo_Type_ExtensionField_Reader_Only_ReturnsFieldNumbers()
    var
        S: Record "REC FNM Row 91";
        Fresh: Record "REC FNM Row 91";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1);
        S.SetRange(Qty, 3, 5);
        S.FilterGroup(0);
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
        Assert.AreEqual('F0[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 91/REC FNM Row 91/Qty/Qty;F0[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'F0');
        L := '';
        L += 'ExtQty=' + Format(Fresh.FieldNo(ExtQty)) + ';';

        Assert.AreEqual('ExtQty=70000;', L, 'tail');
    end;
}
