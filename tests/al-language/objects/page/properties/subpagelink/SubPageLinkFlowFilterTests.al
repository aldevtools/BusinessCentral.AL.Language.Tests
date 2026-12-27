codeunit 70146 "XA FFL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // Code: field(F) on a CardPart, beside the Date part.

    [Test]
    procedure Code_None()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Code_One()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Code Filter", 'D1');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Code_Or()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetFilter("Code Filter", 'D1|D2');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Code_NotEqual()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetFilter("Code Filter", '<>D1');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Code_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Code Filter", '');
        Show(L);
        Observer.Finish();
    end;

    // Date.

    [Test]
    procedure Date_Range()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Date Filter", DMY2Date(1, 2, 2024), DMY2Date(31, 3, 2024));
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Date_One()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Date Filter", DMY2Date(10, 2, 2024));
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Date_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Date Filter", 0D);
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure CodeAndDate_Both()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Code Filter", 'D2');
        L.SetRange("Date Filter", DMY2Date(1, 2, 2024), DMY2Date(31, 3, 2024));
        Show(L);
        Observer.Finish();
    end;

    // Integer and Enum.

    [Test]
    procedure IntKind_None()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        ShowIntKind(L);
        Observer.Finish();
    end;

    [Test]
    procedure Int_One()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Int Filter", 1);
        ShowIntKind(L);
        Observer.Finish();
    end;

    [Test]
    procedure Int_Range()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetFilter("Int Filter", '1..2');
        ShowIntKind(L);
        Observer.Finish();
    end;

    [Test]
    procedure Int_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Int Filter", 0);
        ShowIntKind(L);
        Observer.Finish();
    end;

    [Test]
    procedure Kind_One()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Kind Filter", "XA FFL Kind"::A);
        ShowIntKind(L);
        Observer.Finish();
    end;

    [Test]
    procedure Kind_NotEqual()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetFilter("Kind Filter", '<>%1', "XA FFL Kind"::A);
        ShowIntKind(L);
        Observer.Finish();
    end;

    [Test]
    procedure Kind_BlankValue()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Kind Filter", "XA FFL Kind"::" ");
        ShowIntKind(L);
        Observer.Finish();
    end;

    // The filter is set on the open TestPage and cleared again.

    [Test]
    procedure PageFilter_Code()
    var
        C: TestPage "XA FFL Card";
    begin
        Seed();
        C.OpenView();
        ObserveCard('open ', C);
        C.Filter.SetFilter("Code Filter", 'D1');
        ObserveCard('set ', C);
        C.Filter.SetFilter("Code Filter", '');
        ObserveCard('cleared ', C);
        C.Close();
        Observer.Finish();
    end;

    [Test]
    procedure PageFilter_Date()
    var
        C: TestPage "XA FFL Card";
    begin
        Seed();
        C.OpenView();
        C.Filter.SetFilter("Date Filter", '02/01/24..03/31/24');
        ObserveCard('set ', C);
        C.Filter.SetFilter("Date Filter", '');
        ObserveCard('cleared ', C);
        C.Close();
        Observer.Finish();
    end;

    [Test]
    procedure PageFilter_IntKind()
    var
        C: TestPage "XA FFL Card IntKind";
    begin
        Seed();
        C.OpenView();
        C.Filter.SetFilter("Int Filter", '1');
        C.Filter.SetFilter("Kind Filter", 'A');
        ObserveIntKind('set ', C);
        C.Filter.SetFilter("Int Filter", '');
        C.Filter.SetFilter("Kind Filter", '');
        ObserveIntKind('cleared ', C);
        C.Close();
        Observer.Finish();
    end;

    // Two filter groups on the FlowFilter.

    [Test]
    procedure Groups_WideThenNarrow()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        SetCodeGroups(L, 'D1|D2', 'D1');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Groups_NarrowThenWide()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        SetCodeGroups(L, 'D1', 'D1|D2');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Groups_Disjoint()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        SetCodeGroups(L, 'D1', 'D2');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Groups_OnlyGroup2()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        SetCodeGroups(L, '', 'D1');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Groups_RecordGroup2ThenPageFilter()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card";
    begin
        Seed();
        SetCodeGroups(L, '', 'D1|D2');
        C.Trap();
        Page.Run(Page::"XA FFL Card", L);
        C.Filter.SetFilter("Code Filter", 'D2');
        ObserveCard('', C);
        C.Close();
        Observer.Finish();
    end;

    // A host without a row.

    [Test]
    procedure NoRow_None()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange(Id, 99);
        ShowFree(L);
        Observer.Finish();
    end;

    [Test]
    procedure NoRow_Filtered()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange(Id, 99);
        SetAll(L);
        ShowFree(L);
        Observer.Finish();
    end;

    [Test]
    procedure NoRow_IdLinkFiltered()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange(Id, 99);
        L.SetRange("Code Filter", 'D1');
        Show(L);
        Observer.Finish();
    end;

    [Test]
    procedure Row_FreeNone()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        ShowFree(L);
        Observer.Finish();
    end;

    [Test]
    procedure Row_FreeFiltered()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        SetAll(L);
        ShowFree(L);
        Observer.Finish();
    end;

    // A new row whose key is not stored.

    [Test]
    procedure New_OpenNewNoFilter()
    var
        C: TestPage "XA FFL Card Free";
    begin
        Seed();
        C.OpenNew();
        ObserveFree('new ', C);
        C.Close();
        Observer.Finish();
    end;

    [Test]
    procedure New_OpenNewThenFilter()
    var
        C: TestPage "XA FFL Card Free";
    begin
        Seed();
        C.OpenNew();
        C.Filter.SetFilter("Code Filter", 'D1');
        C.Filter.SetFilter("Date Filter", '02/01/24..03/31/24');
        C.Filter.SetFilter("Int Filter", '1');
        C.Filter.SetFilter("Kind Filter", 'A');
        ObserveFree('set ', C);
        C.Close();
        Observer.Finish();
    end;

    [Test]
    procedure New_FilteredRunThenNew()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card Free";
    begin
        Seed();
        SetAll(L);
        C.Trap();
        Page.Run(Page::"XA FFL Card Free", L);
        C.New();
        ObserveFree('new ', C);
        C.Close();
        Observer.Finish();
    end;

    [Test]
    procedure New_FilteredRunThenKey()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card Free";
    begin
        Seed();
        SetAll(L);
        C.Trap();
        Page.Run(Page::"XA FFL Card Free", L);
        C.New();
        C.IdCtl.SetValue(7);
        ObserveFree('key ', C);
        Observer.Observe('stored', Format(L.Get(7)));
        C.Close();
        Observer.Finish();
    end;

    [Test]
    procedure New_IdLinkFilteredRunThenNew()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card";
    begin
        Seed();
        L.SetRange("Code Filter", 'D1');
        C.Trap();
        Page.Run(Page::"XA FFL Card", L);
        C.New();
        ObserveCard('new ', C);
        C.Close();
        Observer.Finish();
    end;

    // Through a Provider part.

    [Test]
    procedure Provider_None()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        ShowProv(L);
        Observer.Finish();
    end;

    [Test]
    procedure Provider_HostFiltered()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Code Filter", 'D1');
        ShowProv(L);
        Observer.Finish();
    end;

    [Test]
    procedure Provider_HostFilteredOr()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetFilter("Code Filter", 'D1|D2');
        ShowProv(L);
        Observer.Finish();
    end;

    [Test]
    procedure Provider_OwnFilter()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        ShowProvOwn(L);
        Observer.Finish();
    end;

    [Test]
    procedure Provider_OwnFilterHostFiltered()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Code Filter", 'D1');
        ShowProvOwn(L);
        Observer.Finish();
    end;

    [Test]
    procedure Provider_BareHostFiltered()
    var
        L: Record "XA FFL Line";
        C: TestPage "XA FFL Card ProvBare";
    begin
        Seed();
        L.SetRange("Code Filter", 'D1');
        C.Trap();
        Page.Run(Page::"XA FFL Card ProvBare", L);
        Observer.Observe('a', C.APart.IdCtl.Value() + ' ' + C.APart.AmountCtl.Value() + ' ' + C.APart.FiltersCtl.Value());
        Observer.Observe('b', C.BPart.IdCtl.Value() + ' ' + C.BPart.AmountCtl.Value() + ' ' + C.BPart.FiltersCtl.Value());
        C.Close();
        Observer.Finish();
    end;

    // Part field of another length.

    [Test]
    procedure Length_None()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        ShowLength(L);
        Observer.Finish();
    end;

    [Test]
    procedure Length_One()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Code Filter", 'D1');
        ShowLength(L);
        Observer.Finish();
    end;

    [Test]
    procedure Length_Or()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetFilter("Code Filter", 'D1|D2');
        ShowLength(L);
        Observer.Finish();
    end;

    [Test]
    procedure Length_LongerThanPartField()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetFilter("Code Filter", 'D1|ABCDEFGH');
        ShowLength(L);
        Observer.Finish();
    end;

    // ListPart, in the content area and in the FactBox area.

    [Test]
    procedure List_None()
    var
        L: Record "XA FFL Line";
    begin
        SeedTwoLines();
        ShowLists(L);
        Observer.Finish();
    end;

    [Test]
    procedure List_One()
    var
        L: Record "XA FFL Line";
    begin
        SeedTwoLines();
        L.SetRange("Code Filter", 'D1');
        ShowLists(L);
        Observer.Finish();
    end;

    [Test]
    procedure List_Or()
    var
        L: Record "XA FFL Line";
    begin
        SeedTwoLines();
        L.SetFilter("Code Filter", 'D1|D2');
        ShowLists(L);
        Observer.Finish();
    end;

    // Controls.

    [Test]
    procedure Control_None()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        ShowControl(L);
        Observer.Finish();
    end;

    [Test]
    procedure Control_One()
    var
        L: Record "XA FFL Line";
    begin
        Seed();
        L.SetRange("Code Filter", 'D1');
        ShowControl(L);
        Observer.Finish();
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

    local procedure Show(var L: Record "XA FFL Line")
    var
        C: TestPage "XA FFL Card";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card", L);
        ObserveCard('', C);
        C.Close();
    end;

    local procedure ObserveCard(Step: Text; var C: TestPage "XA FFL Card")
    begin
        Observer.Observe(Step + 'host', C.IdCtl.Value() + ' ' + C.AmountCtl.Value());
        Observer.Observe(Step + 'code', C.CodePart.IdCtl.Value() + ' ' + C.CodePart.AmountCtl.Value() + ' ' + C.CodePart.FiltersCtl.Value());
        Observer.Observe(Step + 'date', C.DatePart.IdCtl.Value() + ' ' + C.DatePart.AmountCtl.Value() + ' ' + C.DatePart.FiltersCtl.Value());
    end;

    local procedure ShowIntKind(var L: Record "XA FFL Line")
    var
        C: TestPage "XA FFL Card IntKind";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card IntKind", L);
        ObserveIntKind('', C);
        C.Close();
    end;

    local procedure ObserveIntKind(Step: Text; var C: TestPage "XA FFL Card IntKind")
    begin
        Observer.Observe(Step + 'host', C.IdCtl.Value() + ' ' + C.AmountCtl.Value());
        Observer.Observe(Step + 'int', C.IntPart.IdCtl.Value() + ' ' + C.IntPart.AmountCtl.Value() + ' ' + C.IntPart.FiltersCtl.Value());
        Observer.Observe(Step + 'kind', C.KindPart.IdCtl.Value() + ' ' + C.KindPart.AmountCtl.Value() + ' ' + C.KindPart.FiltersCtl.Value());
    end;

    local procedure ShowFree(var L: Record "XA FFL Line")
    var
        C: TestPage "XA FFL Card Free";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Free", L);
        ObserveFree('', C);
        C.Close();
    end;

    local procedure ObserveFree(Step: Text; var C: TestPage "XA FFL Card Free")
    begin
        Observer.Observe(Step + 'host', C.IdCtl.Value() + ' ' + C.AmountCtl.Value());
        Observer.Observe(Step + 'code', C.CodePart.IdCtl.Value() + ' ' + C.CodePart.AmountCtl.Value() + ' ' + C.CodePart.FiltersCtl.Value());
        Observer.Observe(Step + 'date', C.DatePart.IdCtl.Value() + ' ' + C.DatePart.AmountCtl.Value() + ' ' + C.DatePart.FiltersCtl.Value());
        Observer.Observe(Step + 'int', C.IntPart.IdCtl.Value() + ' ' + C.IntPart.AmountCtl.Value() + ' ' + C.IntPart.FiltersCtl.Value());
        Observer.Observe(Step + 'kind', C.KindPart.IdCtl.Value() + ' ' + C.KindPart.AmountCtl.Value() + ' ' + C.KindPart.FiltersCtl.Value());
    end;

    local procedure ShowProv(var L: Record "XA FFL Line")
    var
        C: TestPage "XA FFL Card Prov";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Prov", L);
        Observer.Observe('a', C.APart.IdCtl.Value() + ' ' + C.APart.AmountCtl.Value() + ' ' + C.APart.FiltersCtl.Value());
        Observer.Observe('b', C.BPart.IdCtl.Value() + ' ' + C.BPart.AmountCtl.Value() + ' ' + C.BPart.FiltersCtl.Value());
        C.Close();
    end;

    local procedure ShowProvOwn(var L: Record "XA FFL Line")
    var
        C: TestPage "XA FFL Card ProvOwn";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card ProvOwn", L);
        Observer.Observe('a', C.APart.IdCtl.Value() + ' ' + C.APart.AmountCtl.Value() + ' ' + C.APart.FiltersCtl.Value());
        Observer.Observe('b', C.BPart.IdCtl.Value() + ' ' + C.BPart.AmountCtl.Value() + ' ' + C.BPart.FiltersCtl.Value());
        C.Close();
    end;

    local procedure ShowLength(var L: Record "XA FFL Line")
    var
        C: TestPage "XA FFL Card Length";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Length", L);
        Observer.Observe('wide', C.WidePart.IdCtl.Value() + ' ' + C.WidePart.AmountCtl.Value() + ' ' + C.WidePart.FiltersCtl.Value());
        Observer.Observe('narrow', C.NarrowPart.IdCtl.Value() + ' ' + C.NarrowPart.AmountCtl.Value() + ' ' + C.NarrowPart.FiltersCtl.Value());
        C.Close();
    end;

    local procedure ShowLists(var L: Record "XA FFL Line")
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
        Observer.Observe('content', Rows);
        Rows := '';
        if C.BoxList.First() then
            repeat
                Rows += C.BoxList.IdCtl.Value() + ' ' + C.BoxList.AmountCtl.Value() + ' ' + C.BoxList.FiltersCtl.Value() + ';';
            until not C.BoxList.Next();
        Observer.Observe('box', Rows);
        C.Close();
    end;

    local procedure ShowControl(var L: Record "XA FFL Line")
    var
        C: TestPage "XA FFL Card Control";
    begin
        C.Trap();
        Page.Run(Page::"XA FFL Card Control", L);
        Observer.Observe('host', C.IdCtl.Value() + ' ' + C.AmountCtl.Value());
        Observer.Observe('id', C.IdPart.IdCtl.Value() + ' ' + C.IdPart.AmountCtl.Value() + ' ' + C.IdPart.FiltersCtl.Value());
        Observer.Observe('text', C.TextPart.IdCtl.Value() + ' ' + C.TextPart.AmountCtl.Value() + ' ' + C.TextPart.FiltersCtl.Value());
        C.Close();
    end;
}
