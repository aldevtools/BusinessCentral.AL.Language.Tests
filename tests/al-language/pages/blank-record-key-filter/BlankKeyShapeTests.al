// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Shape cells of the blank record of an empty list: ListPlus, no-trigger page and later rows, field class and filter group,
// key order against field order, and a second relation that depends on the first key field's OnValidate.
codeunit 51317 "BKM Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BKM Shape Log";
        Item: Record "BKM Item";
        Assert: Codeunit Assert;

    local procedure Start()
    var
        Row: Record "BKM Item";
        Head: Record "BKM Head";
        Detail: Record "BKM Detail";
    begin
        Row.DeleteAll();
        Head.DeleteAll();
        Detail.DeleteAll();
        Commit();
        Clear(Item);
        Log.SetMode(0);
        ClearLastError();
    end;

    local procedure Done()
    begin
        if GetLastErrorText() <> 'END' then
            Log.Add(' !' + GetLastErrorCode() + ':' + CopyStr(GetLastErrorText(), 1, 40));
        Log.Add('; ');
        ClearLastError();
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'What the page did');
    end;

    // ListPlus
    local procedure Plus(PageId: Integer; Expected: Text)
    begin
        Log.Reset();
        Start();
        Item.SetRange("Doc No.", 'D');
        asserterror OpenPlus(PageId);
        Done();
        Check(Expected);
    end;

    local procedure OpenPlus(PageId: Integer)
    var
        Row: Record "BKM Item";
    begin
        Page.RunModal(PageId, Item);
        Log.Add(' rows=' + Format(Row.Count()));
        Error('END');
    end;

    [ModalPageHandler]
    procedure PlusTFH(var P: TestPage "BKM Plus TF")
    begin
        Log.Add(' h');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlusFFH(var P: TestPage "BKM Plus FF")
    begin
        Log.Add(' h');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlusTTH(var P: TestPage "BKM Plus TT")
    begin
        Log.Add(' h');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlusFTH(var P: TestPage "BKM Plus FT")
    begin
        Log.Add(' h');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('PlusTFH')]
    procedure ListPlusInsertAllowedRepeaterNotEditable()
    begin
        Plus(Page::"BKM Plus TF", ' N(D,0) a(D,0) h q(D,0) rows=0; ');
    end;

    [Test]
    [HandlerFunctions('PlusFFH')]
    procedure ListPlusInsertDeniedRepeaterNotEditable()
    begin
        Plus(Page::"BKM Plus FF", ' N(D,0) a(D,0) h q(D,0) rows=0; ');
    end;

    [Test]
    [HandlerFunctions('PlusTTH')]
    procedure ListPlusInsertAllowedRepeaterEditable()
    begin
        Plus(Page::"BKM Plus TT", ' N(D,0) a(D,0) N(D,0) a(D,0) h q(D,0) rows=0; ');
    end;

    [Test]
    [HandlerFunctions('PlusFTH')]
    procedure ListPlusInsertDeniedRepeaterEditable()
    begin
        Plus(Page::"BKM Plus FT", ' N(D,0) a(D,0) h q(D,0) rows=0; ');
    end;

    // No-trigger page: a row inserted after the open. Op 1 First, 2 GoToKey, 3 SetValue. Filter 0 none, 1 Code range on the
    // key, 2 Boolean on a non-key field, 3 one value on the key.
    local procedure Bare(Op: Integer; PerFilter: Text)
    var
        Filtering: Integer;
        Expected: Text;
    begin
        Log.Reset();
        for Filtering := 0 to 3 do begin
            Start();
            case Filtering of
                1:
                    Item.SetRange("Doc No.", 'A', 'M');
                2:
                    Item.SetRange(Flag, true);
                3:
                    Item.SetRange("Doc No.", 'D');
            end;
            Log.SetMode(Op);
            Log.Add(Format(Filtering) + ':');
            asserterror OpenBare();
            Done();
            // BC did the same under every filter.
            Expected += Format(Filtering) + ':' + PerFilter + '; ';
        end;
        Check(Expected);
    end;

    local procedure OpenBare()
    var
        Row: Record "BKM Item";
    begin
        Page.RunModal(Page::"BKM Bare", Item);
        if Row.FindFirst() then
            Log.Add(StrSubstNo(' t=%1:%2,%3,%4', Row.Count(), Row."Doc No.", Row."Line No.", Row.Flag));
        Error('END');
    end;

    [ModalPageHandler]
    procedure BareH(var P: TestPage "BKM Bare")
    var
        Row: Record "BKM Item";
    begin
        Log.Add(' open(' + P.Doc.Value() + ',' + P.Flag.Value() + ')');
        Row."Doc No." := 'D';
        Row."Line No." := 1;
        Row.Flag := true;
        Row.Insert();
        case Log.GetMode() of
            1:
                Log.Add(' First=' + Format(P.First()));
            2:
                Log.Add(' GoToKey=' + Format(P.GoToKey('D', 1)));
            3:
                P.Flag.SetValue(false);
        end;
        Log.Add(' now(' + P.Doc.Value() + ',' + P.Flag.Value() + ')');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('BareH')]
    procedure NoTriggerPageFirstAfterLaterRow()
    begin
        Bare(1, ' open(,) First=No now(,) t=1:D,1,Yes');
    end;

    [Test]
    [HandlerFunctions('BareH')]
    procedure NoTriggerPageGoToKeyAfterLaterRow()
    begin
        Bare(2, ' open(,) GoToKey=No now(,) t=1:D,1,Yes');
    end;

    [Test]
    [HandlerFunctions('BareH')]
    procedure NoTriggerPageSetValueAfterLaterRow()
    begin
        Bare(3, ' open(,) !TestRowNotFound:The row does not exist on the TestPage.');
    end;

    // Field class and filter group. Case 1 FlowField Integer, 2 FlowField Code, 3 FlowFilter Code, 4 group -1 one field,
    // 5 group -1 two fields, 6 group 0 two fields (control).
    local procedure ClassCells(Pop: Boolean)
    var
        C: Integer;
    begin
        Log.Reset();
        for C := 1 to 7 do begin
            Start();
            case C of
                1:
                    Item.SetRange(Cnt, 5);
                2:
                    Item.SetRange(Name, 'X');
                3:
                    Item.SetRange("Code Filter", 'X');
                4:
                    begin
                        Item.FilterGroup(-1);
                        Item.SetRange("Doc No.", 'D');
                        Item.FilterGroup(0);
                    end;
                5:
                    begin
                        Item.FilterGroup(-1);
                        Item.SetRange("Doc No.", 'D');
                        Item.SetRange("Line No.", 7);
                        Item.FilterGroup(0);
                    end;
                6:
                    begin
                        Item.SetRange("Doc No.", 'D');
                        Item.SetRange("Line No.", 7);
                    end;
                7:
                    begin
                        Item.SetRange("Doc No.", 'D');
                        Item.FilterGroup(-1);
                        Item.SetRange("Line No.", 7);
                        Item.FilterGroup(0);
                    end;
            end;
            Log.Add(Format(C) + ':');
            asserterror OpenClass(Pop);
            Done();
        end;
        Check('1: q(,0,No,f=,c=0,n=); 2: q(,0,No,f=,c=0,n=); 3: q(,0,No,f=,c=0,n=); 4: q(,0,No,f=,c=0,n=); 5: q(,0,No,f=,c=0,n=); 6: q(D,7,No,f=,c=0,n=); 7: q(D,0,No,f=,c=0,n=); ');
    end;

    local procedure OpenClass(Pop: Boolean)
    begin
        if Pop then
            Page.RunModal(Page::"BKM FF Pop", Item)
        else
            Page.RunModal(Page::"BKM FF", Item);
        Error('END');
    end;

    [ModalPageHandler]
    procedure FFH(var P: TestPage "BKM FF")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure FFPopH(var P: TestPage "BKM FF Pop")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('FFH')]
    procedure FieldClassAndFilterGroup()
    begin
        ClassCells(false);
    end;

    [Test]
    [HandlerFunctions('FFPopH')]
    procedure FieldClassAndFilterGroupPopulateAll()
    begin
        ClassCells(true);
    end;

    // Key order against field order
    local procedure OpenSwap(PageId: Integer)
    var
        Swap: Record "BKM Swap";
    begin
        Swap.SetRange(A, 'a');
        Swap.SetRange(B, 'b');
        if PageId = Page::"BKM Swap Pop" then
            Swap.SetRange(C, 'c');
        Page.RunModal(PageId, Swap);
        Error('END');
    end;

    local procedure OpenSame()
    var
        Same: Record "BKM Same";
    begin
        Same.SetRange(A, 'a');
        Same.SetRange(B, 'b');
        Page.RunModal(Page::"BKM Same List", Same);
        Error('END');
    end;

    local procedure OpenSwapView()
    var
        P: TestPage "BKM Swap View";
    begin
        P.OpenEdit();
        P.Close();
        Error('END');
    end;

    [ModalPageHandler]
    procedure SwapH(var P: TestPage "BKM Swap List")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SwapPopH(var P: TestPage "BKM Swap Pop")
    begin
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure SameH(var P: TestPage "BKM Same List")
    begin
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('SwapH')]
    procedure KeyOrderDiffersFromFieldOrderRunModal()
    begin
        Log.Reset();
        Start();
        asserterror OpenSwap(Page::"BKM Swap List");
        Done();
        Check(' vB(A,B|,) vA(A,B|,) Ntrue(A,B|,) a(A,B|A,B) q(A,B|A,B); ');
    end;

    [Test]
    procedure KeyOrderDiffersFromFieldOrderSourceTableView()
    begin
        Log.Reset();
        Start();
        asserterror OpenSwapView();
        Done();
        Check(' vB(A,B|,) vA(A,B|,) Ntrue(A,B|,) a(A,B|A,B) q(A,B|A,B); ');
    end;

    [Test]
    [HandlerFunctions('SameH')]
    procedure KeyOrderEqualsFieldOrder()
    begin
        Log.Reset();
        Start();
        asserterror OpenSame();
        Done();
        Check(' vA(A,B|,) vB(A,B|,) Ntrue(A,B|,) a(A,B|A,B) q(A,B|A,B); ');
    end;

    [Test]
    [HandlerFunctions('SwapPopH')]
    procedure KeyOrderWithPopulateAllFieldsAndNonKeyFilter()
    begin
        Log.Reset();
        Start();
        asserterror OpenSwap(Page::"BKM Swap Pop");
        Done();
        Check(' vB(A,B|,) vA(A,B|,) vC(A,B,C|,,) Ntrue(A,B|,); ');
    end;

    // Two related key fields. Case 0 the second value is found with and without the first OnValidate, 1 only after it,
    // 2 only before it, 3 never.
    [Test]
    [HandlerFunctions('PairH')]
    procedure SecondRelationAfterTheFirstOnValidate()
    var
        Head: Record "BKM Head";
        Detail: Record "BKM Detail";
        C: Integer;
    begin
        Log.Reset();
        for C := 0 to 3 do begin
            Start();
            Head."No." := 'A';
            Head.Insert();
            if C <> 3 then begin
                if C = 1 then
                    Detail.Grp := 'G1'
                else
                    Detail.Grp := '';
                Detail."Code" := 'D2';
                Detail.Insert();
            end;
            Commit();
            Log.SetMode(C);
            Log.Add(Format(C) + ':');
            asserterror OpenPair();
            Done();
        end;
        Check('0: v1(A,D2,) v2(A,D2,) N(A,D2,) h[|] q(A,D2,); ' +
            '1: v1(A,D2,G1) v2(A,D2,G1) N(A,D2,G1) h[|] q(A,D2,G1); ' +
            '2: v1(A,D2,G9) h[DB:RecordNotFound|The field K2 of table BKM Pair contains a value (D2) that cannot be found in the related table (BKM Detail).] q(A,D2,G9); ' +
            '3: v1(A,D2,) h[DB:RecordNotFound|The field K2 of table BKM Pair contains a value (D2) that cannot be found in the related table (BKM Detail).] q(A,D2,); ');
    end;

    local procedure OpenPair()
    var
        Pair: Record "BKM Pair";
    begin
        Pair.SetRange(K1, 'A');
        Pair.SetRange(K2, 'D2');
        Page.RunModal(Page::"BKM Pair List", Pair);
        Error('END');
    end;

    [ModalPageHandler]
    procedure PairH(var P: TestPage "BKM Pair List")
    begin
        Log.Add(' h[' + GetLastErrorCode() + '|' + GetLastErrorText() + ']');
        P.OK().Invoke();
    end;
}
