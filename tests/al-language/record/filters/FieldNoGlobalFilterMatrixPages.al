// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fieldno-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALTFixtureCleanup (60019); own objects see FieldNoGlobalFilterMatrixObjects.al
// Probe (al-runner issue 9809, review of runner PR 10635): FieldNoGlobalFilter.al and FieldNoGlobalFilterForms.al measured
//   FieldNo of a variable while another variable of the table holds a filter in filter group 1 for one reader, one setter
//   and a few filter forms. This file measures the shapes next to them as a matrix: the page that sets the filter in OnOpenPage (List, Card, Worksheet; OpenView, OpenEdit; SetRange, SetFilter, a disjunction, two fields; group 0, 1 and 2), a SourceTableView, a TestPage Filter write, a page extension OnOpenPage, and a page and its extension both writing.
//   Every cell reads, on the setter, the reader and a fresh variable, FieldNo of nine fields (Id, Qty, Qty2, Qty3, Name, a
//   FlowField, a FlowFilter, a Code field, an Enum field), TableName, TableCaption, FieldName and FieldCaption, in the current
//   group and with the group set to 1, and GetFilters of group 1 and 0 (the filter exists and where it is).
// Facts: in every cell FieldNo is 1,2,3,4,5,11,12,6,13 in every group and for every state of the variable; the held filter
//   shows in GetFilters of group 1 on every variable of the table.
// local object: a filter in group 1 stays on the table for the session (FieldNoGlobalFilter.al, FilterGroupOtherVariable.al), so
//   each cell has its own table (and its own page).
// BC versions: 27, 28, 29 (the standalone cells passed on local 27.5, 28.5 and 29.0 containers; the corpus CI measures them again)

codeunit 74619 "REC FNM Pages"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldNo_Page_List_OpenView_OnOpenPage_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 01";
        Fresh: Record "REC FNM Row 92";
        Fresh2: Record "REC FNM Row 92";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 92/REC FNM Row 92/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 92/REC FNM Row 92/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenEdit_OnOpenPage_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 02";
        Fresh: Record "REC FNM Row 93";
        Fresh2: Record "REC FNM Row 93";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenEdit();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 93/REC FNM Row 93/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 93/REC FNM Row 93/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_Card_OpenView_OnOpenPage_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 03";
        Fresh: Record "REC FNM Row 94";
        Fresh2: Record "REC FNM Row 94";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 94/REC FNM Row 94/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 94/REC FNM Row 94/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_Card_OpenEdit_OnOpenPage_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 04";
        Fresh: Record "REC FNM Row 95";
        Fresh2: Record "REC FNM Row 95";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenEdit();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 95/REC FNM Row 95/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 95/REC FNM Row 95/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_Worksheet_OpenView_OnOpenPage_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 05";
        Fresh: Record "REC FNM Row 96";
        Fresh2: Record "REC FNM Row 96";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 96/REC FNM Row 96/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 96/REC FNM Row 96/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_Worksheet_OpenEdit_OnOpenPage_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 06";
        Fresh: Record "REC FNM Row 97";
        Fresh2: Record "REC FNM Row 97";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenEdit();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 97/REC FNM Row 97/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 97/REC FNM Row 97/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_SetFilter_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 07";
        Fresh: Record "REC FNM Row 98";
        Fresh2: Record "REC FNM Row 98";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 98/REC FNM Row 98/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 98/REC FNM Row 98/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: >=3;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_Disjunction_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 08";
        Fresh: Record "REC FNM Row 99";
        Fresh2: Record "REC FNM Row 99";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 99/REC FNM Row 99/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1|3;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 99/REC FNM Row 99/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 1|3;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_TwoFields_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 09";
        Fresh: Record "REC FNM Row 100";
        Fresh2: Record "REC FNM Row 100";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 100/REC FNM Row 100/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 100/REC FNM Row 100/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_Group2_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 10";
        Fresh: Record "REC FNM Row 101";
        Fresh2: Record "REC FNM Row 101";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 101/REC FNM Row 101/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 101/REC FNM Row 101/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_Group0_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 11";
        Fresh: Record "REC FNM Row 102";
        Fresh2: Record "REC FNM Row 102";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 102/REC FNM Row 102/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 102/REC FNM Row 102/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_NoFilterWritten_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 12";
        Fresh: Record "REC FNM Row 103";
        Fresh2: Record "REC FNM Row 103";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 103/REC FNM Row 103/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 103/REC FNM Row 103/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_NoFilter_TestPageFilterWrite_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 13";
        Fresh: Record "REC FNM Row 104";
        Fresh2: Record "REC FNM Row 104";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        P.Filter.SetFilter(Qty, '>=3');
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 104/REC FNM Row 104/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 104/REC FNM Row 104/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_FilterAndTestPageFilterWrite_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 14";
        Fresh: Record "REC FNM Row 105";
        Fresh2: Record "REC FNM Row 105";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        P.Filter.SetFilter(Qty, '>=1');
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 105/REC FNM Row 105/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 105/REC FNM Row 105/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_FilterThenGotoRecord_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 15";
        Fresh: Record "REC FNM Row 106";
        Fresh2: Record "REC FNM Row 106";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        P.First();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 106/REC FNM Row 106/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 106/REC FNM Row 106/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_SourceTableView_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 16";
        Fresh: Record "REC FNM Row 107";
        Fresh2: Record "REC FNM Row 107";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 107/REC FNM Row 107/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 107/REC FNM Row 107/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_PageExt_List_OpenView_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 17";
        Fresh: Record "REC FNM Row 108";
        Fresh2: Record "REC FNM Row 108";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 108/REC FNM Row 108/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 108/REC FNM Row 108/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_PageExt_List_OpenEdit_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 18";
        Fresh: Record "REC FNM Row 109";
        Fresh2: Record "REC FNM Row 109";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenEdit();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 109/REC FNM Row 109/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 109/REC FNM Row 109/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_PageExt_Card_OpenView_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 19";
        Fresh: Record "REC FNM Row 110";
        Fresh2: Record "REC FNM Row 110";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 110/REC FNM Row 110/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 110/REC FNM Row 110/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_PageExt_And_Base_Both_Write_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 20";
        Fresh: Record "REC FNM Row 111";
        Fresh2: Record "REC FNM Row 111";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 111/REC FNM Row 111/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'Open');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 111/REC FNM Row 111/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'Closed');
        L := '';

    end;

    [Test]
    procedure FieldNo_Page_List_OpenView_SetterAlsoRecord_ReturnsFieldNumbers()
    var
        P: TestPage "REC FNM Pg 21";
        Fresh: Record "REC FNM Row 112";
        Fresh2: Record "REC FNM Row 112";
        S: Record "REC FNM Row 112";
        L: Text;
        g: Integer;
    begin
        Cleanup.Initialize();

        S.FilterGroup(1); S.SetRange(Qty2, 1, 2); S.FilterGroup(0);
        P.OpenView();
        g := Fresh.FilterGroup();
        L += 'Open[g' + Format(g) + ']='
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
        L += 'Open[in1]='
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
        Assert.AreEqual('Open[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 112/REC FNM Row 112/Qty/Qty;Open[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'Open');
        L := ''; g := S.FilterGroup();
        L += 'S[g' + Format(g) + ']='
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
        L += 'S[in1]='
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
        Assert.AreEqual('S[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 112/REC FNM Row 112/Qty/Qty;S[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'S');
        L := '';
        P.Close();
        g := Fresh2.FilterGroup();
        L += 'Closed[g' + Format(g) + ']='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En))
            + ' ' + Fresh2.TableName() + '/'
            + Fresh2.TableCaption() + '/'
            + Fresh2.FieldName(Qty) + '/'
            + Fresh2.FieldCaption(Qty) + ';';
        Fresh2.FilterGroup(1);
        L += 'Closed[in1]='
            + Format(Fresh2.FieldNo(Id)) + ','
            + Format(Fresh2.FieldNo(Qty)) + ','
            + Format(Fresh2.FieldNo(Qty2)) + ','
            + Format(Fresh2.FieldNo(Qty3)) + ','
            + Format(Fresh2.FieldNo(Name)) + ','
            + Format(Fresh2.FieldNo(Cnt)) + ','
            + Format(Fresh2.FieldNo(FlowF)) + ','
            + Format(Fresh2.FieldNo(Cd)) + ','
            + Format(Fresh2.FieldNo(En)) + ';';
        L += 'GF1=' + Fresh2.GetFilters() + ';';
        Fresh2.FilterGroup(g);
        L += 'GF0=' + Fresh2.GetFilters() + ';';
        Assert.AreEqual('Closed[g0]=1,2,3,4,5,11,12,6,13 REC FNM Row 112/REC FNM Row 112/Qty/Qty;Closed[in1]=1,2,3,4,5,11,12,6,13;GF1=Qty: 3..5, Qty2: 1..2;GF0=;', L, 'Closed');
        L := '';

    end;
}
