// SubPageLink field(F) where F is a FlowFilter of the host table: what the part gets.
// Measured on real BC 27.5, 28.5 and 29.0. All three answer the same, with one exception: a Date filter on the blank
// date reaches the part on 27.5 and 28.5, not on 29.0 (Date_BlankValue).
// Each observed line is "<Id> <Amount>" for the host and "<Id> <Amount> g4=[<filters of group 4>] g0=[<filters of group 0>]"
// for a part. The data and the objects are described in SubPageLinkFlowFilterObjects.al.
codeunit 70146 "XA FFL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // Code: field(F) on a CardPart, beside the Date part.

    [Test]
    procedure Code_None()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A host without a filter on the Code FlowFilter gives the part no filter.
        Seed();
        VerifyCard(L, '1 1,111.00', P('1,111.00', 'Id: 1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Code_One()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] One Code value in the host's filter reaches the part.
        Seed();
        L.SetRange("Code Filter", 'D1');
        VerifyCard(L, '1 1.00', P('1.00', 'Id: 1, Code Filter: D1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Code_Or()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] An "or" expression reaches the part unchanged.
        Seed();
        L.SetFilter("Code Filter", 'D1|D2');
        VerifyCard(L, '1 11.00', P('11.00', 'Id: 1, Code Filter: D1|D2'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Code_NotEqual()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A "not equal" expression reaches the part unchanged.
        Seed();
        L.SetFilter("Code Filter", '<>D1');
        VerifyCard(L, '1 1,110.00', P('1,110.00', 'Id: 1, Code Filter: <>D1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Code_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A filter on the blank Code value reaches the part.
        Seed();
        L.SetRange("Code Filter", '');
        VerifyCard(L, '1 1,100.00', P('1,100.00', 'Id: 1, Code Filter: '''''), P('1,111.00', 'Id: 1'));
    end;

    // Date.

    [Test]
    procedure Date_Range()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A date range reaches the part.
        Seed();
        L.SetRange("Date Filter", DMY2Date(1, 2, 2024), DMY2Date(31, 3, 2024));
        VerifyCard(L, '1 110.00', P('1,111.00', 'Id: 1'), P('110.00', 'Id: 1, Date Filter: 02/01/24..03/31/24'));
    end;

    [Test]
    procedure Date_One()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] One date reaches the part.
        Seed();
        L.SetRange("Date Filter", DMY2Date(10, 2, 2024));
        VerifyCard(L, '1 10.00', P('1,111.00', 'Id: 1'), P('10.00', 'Id: 1, Date Filter: 02/10/24'));
    end;

    [Test]
    procedure Date_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A filter on the blank date reaches the part before BC 29, and not on BC 29.
        Seed();
        L.SetRange("Date Filter", 0D);
#if BC29PLUS
        VerifyCard(L, '1 1,000.00', P('1,111.00', 'Id: 1'), P('1,111.00', 'Id: 1'));
#else
        VerifyCard(L, '1 1,000.00', P('1,111.00', 'Id: 1'), P('1,000.00', 'Id: 1, Date Filter: '''''));
#endif
    end;

    [Test]
    procedure CodeAndDate_Both()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] With two host filters, each part gets only the FlowFilter it links.
        Seed();
        L.SetRange("Code Filter", 'D2');
        L.SetRange("Date Filter", DMY2Date(1, 2, 2024), DMY2Date(31, 3, 2024));
        VerifyCard(L, '1 10.00', P('10.00', 'Id: 1, Code Filter: D2'), P('110.00', 'Id: 1, Date Filter: 02/01/24..03/31/24'));
    end;

    // Integer and Enum.

    [Test]
    procedure IntKind_None()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A host without an Integer or Enum filter gives the parts no filter.
        Seed();
        VerifyIntKind(L, '1 1,111.00', P('1,111.00', 'Id: 1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Int_One()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] One Integer value reaches the part.
        Seed();
        L.SetRange("Int Filter", 1);
        VerifyIntKind(L, '1 1.00', P('1.00', 'Id: 1, Int Filter: 1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Int_Range()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] An Integer range reaches the part.
        Seed();
        L.SetFilter("Int Filter", '1..2');
        VerifyIntKind(L, '1 11.00', P('11.00', 'Id: 1, Int Filter: 1..2'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Int_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A filter on the Integer value 0 reaches the part.
        Seed();
        L.SetRange("Int Filter", 0);
        VerifyIntKind(L, '1 1,100.00', P('1,100.00', 'Id: 1, Int Filter: 0'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Kind_One()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] One Enum value reaches the part.
        Seed();
        L.SetRange("Kind Filter", "XA FFL Kind"::A);
        VerifyIntKind(L, '1 1.00', P('1,111.00', 'Id: 1'), P('1.00', 'Id: 1, Kind Filter: A'));
    end;

    [Test]
    procedure Kind_NotEqual()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A "not equal" Enum filter reaches the part.
        Seed();
        L.SetFilter("Kind Filter", '<>%1', "XA FFL Kind"::A);
        VerifyIntKind(L, '1 1,110.00', P('1,111.00', 'Id: 1'), P('1,110.00', 'Id: 1, Kind Filter: <>A'));
    end;

    [Test]
    procedure Kind_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A filter on the blank Enum value reaches the part.
        Seed();
        L.SetRange("Kind Filter", "XA FFL Kind"::" ");
        VerifyIntKind(L, '1 1,100.00', P('1,111.00', 'Id: 1'), P('1,100.00', 'Id: 1, Kind Filter: '' '''));
    end;

    // The filter is set on the open TestPage and cleared again.

    [Test]
    procedure PageFilter_Code()
    var
        C: TestPage "XA FFL Card";
    begin
        // [SCENARIO] A Code filter set on the open page reaches the part; SetFilter with '' leaves it on both.
        Seed();
        C.OpenView();
        AssertCard(C, 'open', '1 1,111.00', P('1,111.00', 'Id: 1'), P('1,111.00', 'Id: 1'));
        C.Filter.SetFilter("Code Filter", 'D1');
        AssertCard(C, 'set', '1 1.00', P('1.00', 'Id: 1, Code Filter: D1'), P('1,111.00', 'Id: 1'));
        C.Filter.SetFilter("Code Filter", '');
        AssertCard(C, 'cleared', '1 1.00', P('1.00', 'Id: 1, Code Filter: D1'), P('1,111.00', 'Id: 1'));
        C.Close();
    end;

    [Test]
    procedure PageFilter_Date()
    var
        C: TestPage "XA FFL Card";
    begin
        // [SCENARIO] A date filter set on the open page reaches the part; SetFilter with '' leaves it on both.
        Seed();
        C.OpenView();
        C.Filter.SetFilter("Date Filter", '02/01/24..03/31/24');
        AssertCard(C, 'set', '1 110.00', P('1,111.00', 'Id: 1'), P('110.00', 'Id: 1, Date Filter: 02/01/24..03/31/24'));
        C.Filter.SetFilter("Date Filter", '');
        AssertCard(C, 'cleared', '1 110.00', P('1,111.00', 'Id: 1'), P('110.00', 'Id: 1, Date Filter: 02/01/24..03/31/24'));
        C.Close();
    end;

    [Test]
    procedure PageFilter_IntKind()
    var
        C: TestPage "XA FFL Card IntKind";
    begin
        // [SCENARIO] Integer and Enum filters set on the open page reach the parts and stay after SetFilter with ''.
        Seed();
        C.OpenView();
        C.Filter.SetFilter("Int Filter", '1');
        C.Filter.SetFilter("Kind Filter", 'A');
        AssertIntKind(C, 'set', '1 1.00', P('1.00', 'Id: 1, Int Filter: 1'), P('1.00', 'Id: 1, Kind Filter: A'));
        C.Filter.SetFilter("Int Filter", '');
        C.Filter.SetFilter("Kind Filter", '');
        AssertIntKind(C, 'cleared', '1 1.00', P('1.00', 'Id: 1, Int Filter: 1'), P('1.00', 'Id: 1, Kind Filter: A'));
        C.Close();
    end;

    // Two filter groups on the FlowFilter.

    [Test]
    procedure Groups_WideThenNarrow()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] Group 0 has D1|D2 and group 2 has D1: the part gets the two joined with "&".
        Seed();
        SetCodeGroups(L, 'D1|D2', 'D1');
        VerifyCard(L, '1 1.00', P('1.00', 'Id: 1, Code Filter: D1|D2&D1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Groups_NarrowThenWide()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] Group 0 has D1 and group 2 has D1|D2: the part gets "D1&D1|D2" and sums 11, the host sums 1.
        Seed();
        SetCodeGroups(L, 'D1', 'D1|D2');
        VerifyCard(L, '1 1.00', P('11.00', 'Id: 1, Code Filter: D1&D1|D2'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Groups_Disjoint()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] Group 0 has D1 and group 2 has D2: the part gets "D1&D2".
        Seed();
        SetCodeGroups(L, 'D1', 'D2');
        VerifyCard(L, '1 0.00', P('0.00', 'Id: 1, Code Filter: D1&D2'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Groups_OnlyGroup2()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A filter in group 2 alone reaches the part.
        Seed();
        SetCodeGroups(L, '', 'D1');
        VerifyCard(L, '1 1.00', P('1.00', 'Id: 1, Code Filter: D1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Groups_RecordGroup2ThenPageFilter()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card";
    begin
        // [SCENARIO] The record has D1|D2 in group 2 and the TestPage then filters D2: the part gets both.
        Seed();
        SetCodeGroups(L, '', 'D1|D2');
        C.Trap();
        Page.Run(Page::"XA FFL Card", L);
        C.Filter.SetFilter("Code Filter", 'D2');
        AssertCard(C, 'filtered', '1 10.00', P('11.00', 'Id: 1, Code Filter: D1|D2&D2'), P('1,111.00', 'Id: 1'));
        C.Close();
    end;

    // A host without a row.

    [Test]
    procedure NoRow_None()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A host without a row and without filters: the parts show no row.
        Seed();
        L.SetRange(Id, 99);
        VerifyFree(L, ' ', '  ', '  ', '  ', '  ');
    end;

    [Test]
    procedure NoRow_Filtered()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A host without a row but with FlowFilters: parts linked on the FlowFilter only show no row.
        Seed();
        L.SetRange(Id, 99);
        SetAll(L);
        VerifyFree(L, ' ', '  ', '  ', '  ', '  ');
    end;

    [Test]
    procedure NoRow_IdLinkFiltered()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A host without a row and with a Code filter: parts that also link Id show no row.
        Seed();
        L.SetRange(Id, 99);
        L.SetRange("Code Filter", 'D1');
        VerifyCard(L, ' ', '  ', '  ');
    end;

    [Test]
    procedure Row_FreeNone()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] Parts that link the FlowFilter only have no filter when the host has none.
        Seed();
        VerifyFree(L, '1 1,111.00', P('1,111.00', ''), P('1,111.00', ''), P('1,111.00', ''), P('1,111.00', ''));
    end;

    [Test]
    procedure Row_FreeFiltered()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] Parts that link the FlowFilter only get the host's filter.
        Seed();
        SetAll(L);
        VerifyFree(L, '1 0.00', P('1.00', 'Code Filter: D1'), P('110.00', 'Date Filter: 02/01/24..03/31/24'), P('1.00', 'Int Filter: 1'), P('1.00', 'Kind Filter: A'));
    end;

    // A new row whose key is not stored.

    [Test]
    procedure New_OpenNewNoFilter()
    var
        C: TestPage "XA FFL Card Free";
    begin
        // [SCENARIO] OpenNew without filters: the parts show no row.
        Seed();
        C.OpenNew();
        AssertFree(C, 'new', '0 0.00', '  ', '  ', '  ', '  ');
        C.Close();
    end;

    [Test]
    procedure New_OpenNewThenFilter()
    var
        C: TestPage "XA FFL Card Free";
    begin
        // [SCENARIO] Filters set after OpenNew reach the parts.
        Seed();
        C.OpenNew();
        C.Filter.SetFilter("Code Filter", 'D1');
        C.Filter.SetFilter("Date Filter", '02/01/24..03/31/24');
        C.Filter.SetFilter("Int Filter", '1');
        C.Filter.SetFilter("Kind Filter", 'A');
        AssertFree(C, 'set', '1 0.00', P('1.00', 'Code Filter: D1'), P('110.00', 'Date Filter: 02/01/24..03/31/24'), P('1.00', 'Int Filter: 1'), P('1.00', 'Kind Filter: A'));
        C.Close();
    end;

    [Test]
    procedure New_FilteredRunThenNew()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card Free";
    begin
        // [SCENARIO] New() on a filtered page: the parts show no row and keep the filter.
        Seed();
        SetAll(L);
        C.Trap();
        Page.Run(Page::"XA FFL Card Free", L);
        C.New();
        AssertFree(C, 'new', '0 0.00', NoRowPart('Code Filter: D1'), NoRowPart('Date Filter: 02/01/24..03/31/24'), NoRowPart('Int Filter: 1'), NoRowPart('Kind Filter: A'));
        C.Close();
    end;

    [Test]
    procedure New_FilteredRunThenKey()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card Free";
    begin
        // [SCENARIO] A key typed into the new row, before it is stored, leaves the parts without a row.
        Seed();
        SetAll(L);
        C.Trap();
        Page.Run(Page::"XA FFL Card Free", L);
        C.New();
        C.IdCtl.SetValue(7);
        AssertFree(C, 'key', '7 0.00', NoRowPart('Code Filter: D1'), NoRowPart('Date Filter: 02/01/24..03/31/24'), NoRowPart('Int Filter: 1'), NoRowPart('Kind Filter: A'));
        Assert.IsFalse(L.Get(7), 'the new row is not stored yet');
        C.Close();
    end;

    [Test]
    procedure New_IdLinkFilteredRunThenNew()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card";
    begin
        // [SCENARIO] New() on a filtered page with parts that link Id: no row, the filters are on the parts.
        Seed();
        L.SetRange("Code Filter", 'D1');
        C.Trap();
        Page.Run(Page::"XA FFL Card", L);
        C.New();
        AssertCard(C, 'new', '0 0.00', NoRowPart('Id: 1, Code Filter: D1'), NoRowPart('Id: 1'));
        C.Close();
    end;

    // Through a Provider part.

    [Test]
    procedure Provider_None()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] No filter on the host: neither the provider part nor the provided part has one.
        Seed();
        VerifyProv(L, P('1,111.00', 'Id: 1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Provider_HostFiltered()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] The host's filter reaches the provider part and, through it, the provided part.
        Seed();
        L.SetRange("Code Filter", 'D1');
        VerifyProv(L, P('1.00', 'Id: 1, Code Filter: D1'), P('1.00', 'Id: 1, Code Filter: D1'));
    end;

    [Test]
    procedure Provider_HostFilteredOr()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] An "or" expression passes both steps unchanged.
        Seed();
        L.SetFilter("Code Filter", 'D1|D2');
        VerifyProv(L, P('11.00', 'Id: 1, Code Filter: D1|D2'), P('11.00', 'Id: 1, Code Filter: D1|D2'));
    end;

    [Test]
    procedure Provider_OwnFilter()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] The provider part filters D2 with filter(): the provided part gets D2 from it.
        Seed();
        VerifyProvOwn(L, P('10.00', 'Id: 1, Code Filter: D2'), P('10.00', 'Id: 1, Code Filter: D2'));
    end;

    [Test]
    procedure Provider_OwnFilterHostFiltered()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] The provided part takes the provider part's filter, not the host's.
        Seed();
        L.SetRange("Code Filter", 'D1');
        VerifyProvOwn(L, P('10.00', 'Id: 1, Code Filter: D2'), P('10.00', 'Id: 1, Code Filter: D2'));
    end;

    [Test]
    procedure Provider_BareHostFiltered()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card ProvBare";
    begin
        // [SCENARIO] A provider part without a filter on the FlowFilter gives none, whatever the host filters.
        Seed();
        L.SetRange("Code Filter", 'D1');
        C.Trap();
        Page.Run(Page::"XA FFL Card ProvBare", L);
        Assert.AreEqual(P('1,111.00', 'Id: 1'), C.APart.IdCtl.Value() + ' ' + C.APart.AmountCtl.Value() + ' ' + C.APart.FiltersCtl.Value(), 'provider part');
        Assert.AreEqual(P('1,111.00', 'Id: 1'), C.BPart.IdCtl.Value() + ' ' + C.BPart.AmountCtl.Value() + ' ' + C.BPart.FiltersCtl.Value(), 'provided part');
        C.Close();
    end;

    // Part field of another length.

    [Test]
    procedure Length_None()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] No host filter: the parts with a longer and a shorter Code FlowFilter have none.
        Seed();
        VerifyLength(L, P('1,111.00', 'Id: 1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Length_One()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] One value reaches a longer and a shorter Code FlowFilter.
        Seed();
        L.SetRange("Code Filter", 'D1');
        VerifyLength(L, P('1.00', 'Id: 1, Code Filter: D1'), P('1.00', 'Id: 1, Code Filter: D1'));
    end;

    [Test]
    procedure Length_Or()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] An "or" expression reaches a longer and a shorter Code FlowFilter.
        Seed();
        L.SetFilter("Code Filter", 'D1|D2');
        VerifyLength(L, P('11.00', 'Id: 1, Code Filter: D1|D2'), P('11.00', 'Id: 1, Code Filter: D1|D2'));
    end;

    [Test]
    procedure Length_LongerThanPartField()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] A value longer than the part's Code[5] FlowFilter: that part shows no row, the longer one works.
        Seed();
        L.SetFilter("Code Filter", 'D1|ABCDEFGH');
        VerifyLength(L, P('1.00', 'Id: 1, Code Filter: D1|ABCDEFGH'), '  ');
    end;

    // ListPart, in the content area and in the FactBox area.

    [Test]
    procedure List_None()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] ListParts without a host filter have no filter on the FlowFilter.
        SeedTwoLines();
        VerifyLists(L, '1 1,111.00 g4=[] g0=[];2 30,000.00 g4=[] g0=[];0 0.00 g4=[] g0=[];', '1 1,111.00 g4=[Id: 1] g0=[];');
    end;

    [Test]
    procedure List_One()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] One value reaches a ListPart in the content area and one in the FactBox area.
        SeedTwoLines();
        L.SetRange("Code Filter", 'D1');
        VerifyLists(L, '1 1.00 g4=[Code Filter: D1] g0=[];2 10,000.00 g4=[Code Filter: D1] g0=[];0 0.00 g4=[Code Filter: D1] g0=[];', '1 1.00 g4=[Id: 1, Code Filter: D1] g0=[];');
    end;

    [Test]
    procedure List_Or()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] An "or" expression reaches both ListParts.
        SeedTwoLines();
        L.SetFilter("Code Filter", 'D1|D2');
        VerifyLists(L, '1 11.00 g4=[Code Filter: D1|D2] g0=[];2 10,000.00 g4=[Code Filter: D1|D2] g0=[];0 0.00 g4=[Code Filter: D1|D2] g0=[];', '1 11.00 g4=[Id: 1, Code Filter: D1|D2] g0=[];');
    end;

    // Controls.

    [Test]
    procedure Control_None()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] Control: a part linking Id only and a part with field(filter(F)), host without a filter.
        Seed();
        VerifyControl(L, '1 1,111.00', P('1,111.00', 'Id: 1'), P('1,111.00', 'Id: 1'));
    end;

    [Test]
    procedure Control_One()
    var
        L: Record "XA FFL Line";
    begin
        // [SCENARIO] Control: the part linking Id only gets no FlowFilter, field(filter(F)) passes it.
        Seed();
        L.SetRange("Code Filter", 'D1');
        VerifyControl(L, '1 1.00', P('1,111.00', 'Id: 1'), P('1.00', 'Id: 1, Code Filter: D1'));
    end;

    local procedure Seed()
    var
        L: Record "XA FFL Line";
        E: Record "XA FFL Entry";
        W: Record "XA FFL Wide";
        N: Record "XA FFL Narrow";
    begin
        L.DeleteAll();
        E.DeleteAll();
        W.DeleteAll();
        N.DeleteAll();
        L.Id := 1;
        L.Insert();
        W.Id := 1;
        W.Insert();
        N.Id := 1;
        N.Insert();
        Add(1, 1, 'D1', DMY2Date(10, 1, 2024), 1, "XA FFL Kind"::A, 1);
        Add(2, 1, 'D2', DMY2Date(10, 2, 2024), 2, "XA FFL Kind"::B, 10);
        Add(3, 1, '', DMY2Date(10, 3, 2024), 0, "XA FFL Kind"::" ", 100);
        Add(4, 1, '', 0D, 0, "XA FFL Kind"::" ", 1000);
    end;

    local procedure SeedTwoLines()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.Id := 2;
        L.Insert();
        Add(5, 2, 'D1', DMY2Date(10, 1, 2024), 1, "XA FFL Kind"::A, 10000);
        Add(6, 2, '', 0D, 0, "XA FFL Kind"::" ", 20000);
    end;

    local procedure Add(No: Integer; LineId: Integer; EntryCode: Code[20]; EntryDate: Date; Number: Integer; Kind: Enum "XA FFL Kind"; Amount: Decimal)
    var
        E: Record "XA FFL Entry";
    begin
        E."Entry No." := No;
        E."Line Id" := LineId;
        E.Code := EntryCode;
        E.D := EntryDate;
        E.N := Number;
        E.Kind := Kind;
        E.Amount := Amount;
        E.Insert();
    end;

    local procedure SetAll(var L: Record "XA FFL Line")
    begin
        L.SetRange("Code Filter", 'D1');
        L.SetRange("Date Filter", DMY2Date(1, 2, 2024), DMY2Date(31, 3, 2024));
        L.SetRange("Int Filter", 1);
        L.SetRange("Kind Filter", "XA FFL Kind"::A);
    end;

    local procedure SetCodeGroups(var L: Record "XA FFL Line"; Group0: Text; Group2: Text)
    begin
        if Group0 <> '' then
            L.SetFilter("Code Filter", Group0);
        L.FilterGroup(2);
        L.SetFilter("Code Filter", Group2);
        L.FilterGroup(0);
    end;

    // What a part with row 1 shows: its Amount and the filters of filter group 4.
    local procedure P(Amount: Text; Group4: Text): Text
    begin
        exit('1 ' + Amount + ' g4=[' + Group4 + '] g0=[]');
    end;

    // What a part without a row shows when its trigger text from before is still there.
    local procedure NoRowPart(Group4: Text): Text
    begin
        exit('  g4=[' + Group4 + '] g0=[]');
    end;

    local procedure VerifyCard(var L: Record "XA FFL Line"; Host: Text; CodeExp: Text; DateExp: Text)
    var
        C: TestPage "XA FFL Card";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card", L);
        AssertCard(C, 'run', Host, CodeExp, DateExp);
        C.Close();
    end;

    local procedure AssertCard(var C: TestPage "XA FFL Card"; Step: Text; Host: Text; CodeExp: Text; DateExp: Text)
    begin
        Assert.AreEqual(Host, C.IdCtl.Value() + ' ' + C.AmountCtl.Value(), Step + ' host');
        Assert.AreEqual(CodeExp, C.CodePart.IdCtl.Value() + ' ' + C.CodePart.AmountCtl.Value() + ' ' + C.CodePart.FiltersCtl.Value(), Step + ' code part');
        Assert.AreEqual(DateExp, C.DatePart.IdCtl.Value() + ' ' + C.DatePart.AmountCtl.Value() + ' ' + C.DatePart.FiltersCtl.Value(), Step + ' date part');
    end;

    local procedure VerifyIntKind(var L: Record "XA FFL Line"; Host: Text; IntExp: Text; KindExp: Text)
    var
        C: TestPage "XA FFL Card IntKind";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card IntKind", L);
        AssertIntKind(C, 'run', Host, IntExp, KindExp);
        C.Close();
    end;

    local procedure AssertIntKind(var C: TestPage "XA FFL Card IntKind"; Step: Text; Host: Text; IntExp: Text; KindExp: Text)
    begin
        Assert.AreEqual(Host, C.IdCtl.Value() + ' ' + C.AmountCtl.Value(), Step + ' host');
        Assert.AreEqual(IntExp, C.IntPart.IdCtl.Value() + ' ' + C.IntPart.AmountCtl.Value() + ' ' + C.IntPart.FiltersCtl.Value(), Step + ' int part');
        Assert.AreEqual(KindExp, C.KindPart.IdCtl.Value() + ' ' + C.KindPart.AmountCtl.Value() + ' ' + C.KindPart.FiltersCtl.Value(), Step + ' kind part');
    end;

    local procedure VerifyFree(var L: Record "XA FFL Line"; Host: Text; CodeExp: Text; DateExp: Text; IntExp: Text; KindExp: Text)
    var
        C: TestPage "XA FFL Card Free";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Free", L);
        AssertFree(C, 'run', Host, CodeExp, DateExp, IntExp, KindExp);
        C.Close();
    end;

    local procedure AssertFree(var C: TestPage "XA FFL Card Free"; Step: Text; Host: Text; CodeExp: Text; DateExp: Text; IntExp: Text; KindExp: Text)
    begin
        Assert.AreEqual(Host, C.IdCtl.Value() + ' ' + C.AmountCtl.Value(), Step + ' host');
        Assert.AreEqual(CodeExp, C.CodePart.IdCtl.Value() + ' ' + C.CodePart.AmountCtl.Value() + ' ' + C.CodePart.FiltersCtl.Value(), Step + ' code part');
        Assert.AreEqual(DateExp, C.DatePart.IdCtl.Value() + ' ' + C.DatePart.AmountCtl.Value() + ' ' + C.DatePart.FiltersCtl.Value(), Step + ' date part');
        Assert.AreEqual(IntExp, C.IntPart.IdCtl.Value() + ' ' + C.IntPart.AmountCtl.Value() + ' ' + C.IntPart.FiltersCtl.Value(), Step + ' int part');
        Assert.AreEqual(KindExp, C.KindPart.IdCtl.Value() + ' ' + C.KindPart.AmountCtl.Value() + ' ' + C.KindPart.FiltersCtl.Value(), Step + ' kind part');
    end;

    local procedure VerifyProv(var L: Record "XA FFL Line"; AExp: Text; BExp: Text)
    var
        C: TestPage "XA FFL Card Prov";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Prov", L);
        Assert.AreEqual(AExp, C.APart.IdCtl.Value() + ' ' + C.APart.AmountCtl.Value() + ' ' + C.APart.FiltersCtl.Value(), 'provider part');
        Assert.AreEqual(BExp, C.BPart.IdCtl.Value() + ' ' + C.BPart.AmountCtl.Value() + ' ' + C.BPart.FiltersCtl.Value(), 'provided part');
        C.Close();
    end;

    local procedure VerifyProvOwn(var L: Record "XA FFL Line"; AExp: Text; BExp: Text)
    var
        C: TestPage "XA FFL Card ProvOwn";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card ProvOwn", L);
        Assert.AreEqual(AExp, C.APart.IdCtl.Value() + ' ' + C.APart.AmountCtl.Value() + ' ' + C.APart.FiltersCtl.Value(), 'provider part');
        Assert.AreEqual(BExp, C.BPart.IdCtl.Value() + ' ' + C.BPart.AmountCtl.Value() + ' ' + C.BPart.FiltersCtl.Value(), 'provided part');
        C.Close();
    end;

    local procedure VerifyLength(var L: Record "XA FFL Line"; WideExp: Text; NarrowExp: Text)
    var
        C: TestPage "XA FFL Card Length";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Length", L);
        Assert.AreEqual(WideExp, C.WidePart.IdCtl.Value() + ' ' + C.WidePart.AmountCtl.Value() + ' ' + C.WidePart.FiltersCtl.Value(), 'longer field');
        Assert.AreEqual(NarrowExp, C.NarrowPart.IdCtl.Value() + ' ' + C.NarrowPart.AmountCtl.Value() + ' ' + C.NarrowPart.FiltersCtl.Value(), 'shorter field');
        C.Close();
    end;

    local procedure VerifyLists(var L: Record "XA FFL Line"; ContentExp: Text; BoxExp: Text)
    var
        C: TestPage "XA FFL Card Lists";
        Rows: Text;
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Lists", L);
        if C.ContentList.First() then
            repeat
                Rows += C.ContentList.IdCtl.Value() + ' ' + C.ContentList.AmountCtl.Value() + ' ' + C.ContentList.FiltersCtl.Value() + ';';
            until not C.ContentList.Next();
        Assert.AreEqual(ContentExp, Rows, 'content area rows');
        Rows := '';
        if C.BoxList.First() then
            repeat
                Rows += C.BoxList.IdCtl.Value() + ' ' + C.BoxList.AmountCtl.Value() + ' ' + C.BoxList.FiltersCtl.Value() + ';';
            until not C.BoxList.Next();
        Assert.AreEqual(BoxExp, Rows, 'FactBox area rows');
        C.Close();
    end;

    local procedure VerifyControl(var L: Record "XA FFL Line"; Host: Text; IdExp: Text; TextExp: Text)
    var
        C: TestPage "XA FFL Card Control";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Control", L);
        Assert.AreEqual(Host, C.IdCtl.Value() + ' ' + C.AmountCtl.Value(), 'host');
        Assert.AreEqual(IdExp, C.IdPart.IdCtl.Value() + ' ' + C.IdPart.AmountCtl.Value() + ' ' + C.IdPart.FiltersCtl.Value(), 'Id link part');
        Assert.AreEqual(TextExp, C.TextPart.IdCtl.Value() + ' ' + C.TextPart.AmountCtl.Value() + ' ' + C.TextPart.FiltersCtl.Value(), 'filter() part');
        C.Close();
    end;
}
