// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473PartsPages.al and the log in R12473ModifyPages.al
// Probe: al-runner issues 12427 and 12428: the built-in View and Edit actions on a list with parts, on temporary pages, and
//   on a card whose part has no rows or rows. Each test asserts one string: the triggers at the open, at View and at Edit,
//   the page state and the values shown.
// Result: a list reads its current row again and runs no part trigger; a part keeps the old value. On a card, a ListPart
//   without rows runs OnAfterGetCurrRecord before the host does; a CardPart without rows does not.
// Measured on BC 28.5.
// Not measured: a part on a temporary list; a part with OnFindRecord or (on a card) OnAfterGetRecord; more than two parts;
//   a CardPart with rows on a card; a write to a temporary row.
// BC versions: 27, 28, 29

codeunit 99974"RVQ Parts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ Log";

    local procedure Init(WithSub: Boolean)
    var
        B: Record "RVQ B";
        S: Record "RVQ Sub";
    begin
        B.DeleteAll();
        B."Line No." := 10000;
        B.Description := 'a';
        B.Insert();
        B."Line No." := 20000;
        B.Description := 'b';
        B.Insert();
        S.DeleteAll();
        if WithSub then begin
            S."Line No." := 10000;
            S.Seq := 1;
            S.Description := 's';
            S.Insert();
        end;
        Log.Take();
    end;

    // The host card cells run with one host row.
    local procedure InitOne(WithSub: Boolean)
    var
        B: Record "RVQ B";
    begin
        Init(WithSub);
        B.Get(20000);
        B.Delete();
    end;

    local procedure Change(WithSub: Boolean)
    var
        B: Record "RVQ B";
        S: Record "RVQ Sub";
    begin
        B.Get(10000);
        B.Description := 'z';
        B.Modify();
        if WithSub then begin
            S.Get(10000, 1);
            S.Description := 'y';
            S.Modify();
        end;
    end;

    local procedure ListPartCell(WithSub: Boolean; Write: Boolean) R: Text
    var
        P: TestPage "RVQ B WithList";
    begin
        Init(WithSub);
        P.OpenEdit();
        P.First();
        R := 'open=' + Log.Take();
        if Write then
            Change(WithSub);
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' lp=' + P.LP.Description.Value + ' after=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take() + ' d=' + P.Description.Value + ' lp=' + P.LP.Description.Value;
    end;

    local procedure CardPartCell(WithSub: Boolean; Write: Boolean) R: Text
    var
        P: TestPage "RVQ B WithCard";
    begin
        Init(WithSub);
        P.OpenEdit();
        P.First();
        R := 'open=' + Log.Take();
        if Write then
            Change(WithSub);
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' cp=' + P.CP.Description.Value + ' after=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take() + ' d=' + P.Description.Value + ' cp=' + P.CP.Description.Value;
    end;

    local procedure BothCell(WithSub: Boolean; Write: Boolean) R: Text
    var
        P: TestPage "RVQ B WithBoth";
    begin
        Init(WithSub);
        P.OpenEdit();
        P.First();
        R := 'open=' + Log.Take();
        if Write then
            Change(WithSub);
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' lp=' + P.LP.Description.Value + ' cp=' + P.CP.Description.Value + ' after=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take() + ' d=' + P.Description.Value + ' lp=' + P.LP.Description.Value + ' cp=' + P.CP.Description.Value;
    end;

    [Test]
    procedure B1_ListPart_Rows()
    begin
        Assert.AreEqual('open=[open lp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) lp.agr(s) lp.agr(s) lp.agcr(s)] view=[agr(10000) agcr(10000)] ed=No no=10000 d=a lp=s after=[] edit=[agr(10000) agcr(10000)] d=a lp=s', ListPartCell(true, false), 'B1_ListPart_Rows');
    end;

    [Test]
    procedure B1_ListPart_Rows_Write()
    begin
        Assert.AreEqual('open=[open lp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) lp.agr(s) lp.agr(s) lp.agcr(s)] view=[agr(10000) agcr(10000)] ed=No no=10000 d=z lp=s after=[] edit=[agr(10000) agcr(10000)] d=z lp=s', ListPartCell(true, true), 'B1_ListPart_Rows_Write');
    end;

    [Test]
    procedure B2_ListPart_Empty_Write()
    begin
        Assert.AreEqual('open=[open lp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) lp.agcr()] view=[agr(10000) agcr(10000)] ed=No no=10000 d=z lp= after=[] edit=[agr(10000) agcr(10000)] d=z lp=', ListPartCell(false, true), 'B2_ListPart_Empty_Write');
    end;

    [Test]
    procedure B3_CardPart_Rows()
    begin
        Assert.AreEqual('open=[open cp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) cp.agr(s) cp.agcr(s)] view=[agr(10000) agcr(10000)] ed=No no=10000 d=a cp=s after=[] edit=[agr(10000) agcr(10000)] d=a cp=s', CardPartCell(true, false), 'B3_CardPart_Rows');
    end;

    [Test]
    procedure B3_CardPart_Rows_Write()
    begin
        Assert.AreEqual('open=[open cp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) cp.agr(s) cp.agcr(s)] view=[agr(10000) agcr(10000)] ed=No no=10000 d=z cp=s after=[] edit=[agr(10000) agcr(10000)] d=z cp=s', CardPartCell(true, true), 'B3_CardPart_Rows_Write');
    end;

    [Test]
    procedure B4_CardPart_Empty_Write()
    begin
        Assert.AreEqual('open=[open cp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) cp.agcr()] view=[agr(10000) agcr(10000)] ed=No no=10000 d=z cp= after=[] edit=[agr(10000) agcr(10000)] d=z cp=', CardPartCell(false, true), 'B4_CardPart_Empty_Write');
    end;

    [Test]
    procedure B5_Both_Rows()
    begin
        Assert.AreEqual('open=[open lp.open cp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) lp.agr(s) lp.agr(s) lp.agcr(s) cp.agr(s) cp.agcr(s)] view=[agr(10000) agcr(10000)] ed=No no=10000 d=a lp=s cp=s after=[] edit=[agr(10000) agcr(10000)] d=a lp=s cp=s', BothCell(true, false), 'B5_Both_Rows');
    end;

    [Test]
    procedure B5_Both_Rows_Write()
    begin
        Assert.AreEqual('open=[open lp.open cp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) lp.agr(s) lp.agr(s) lp.agcr(s) cp.agr(s) cp.agcr(s)] view=[agr(10000) agcr(10000)] ed=No no=10000 d=z lp=s cp=s after=[] edit=[agr(10000) agcr(10000)] d=z lp=s cp=s', BothCell(true, true), 'B5_Both_Rows_Write');
    end;

    [Test]
    procedure B6_Both_Empty_Write()
    begin
        Assert.AreEqual('open=[open lp.open cp.open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) lp.agcr() cp.agcr()] view=[agr(10000) agcr(10000)] ed=No no=10000 d=z lp= cp= after=[] edit=[agr(10000) agcr(10000)] d=z lp= cp=', BothCell(false, true), 'B6_Both_Empty_Write');
    end;

    [Test]
    procedure B7_TempList()
    var
        P: TestPage "RVQ B Temp List";
        R: Text;
        N: Integer;
    begin
        Init(false);
        P.OpenEdit();
        P.First();
        R := 'open=' + Log.Take();
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        P.Edit().Invoke();
        R += ' edit=' + Log.Take() + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N);
        Assert.AreEqual('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] view=[agr(10000) agcr(10000)] ed=No no=10000 d=a edit=[agr(10000) agcr(10000)] no=10000 d=a n=3', R, 'B7_TempList');
    end;

    [Test]
    procedure B7_TempList_Second()
    var
        P: TestPage "RVQ B Temp List";
        R: Text;
    begin
        Init(false);
        P.OpenEdit();
        P.Last();
        R := 'open=' + Log.Take();
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        Assert.AreEqual('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) agcr(0) agr(20000) agr(20000) agcr(20000)] view=[agr(20000) agcr(20000)] no=20000 d=b', R, 'B7_TempList_Second');
    end;

    [Test]
    procedure B8_TempPlain()
    var
        P: TestPage "RVQ B Temp Plain";
        R: Text;
        N: Integer;
    begin
        Init(false);
        P.OpenEdit();
        P.First();
        P.View().Invoke();
        R := 'view ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N);
        Assert.AreEqual('view ed=No no=10000 d=a n=2', R, 'B8_TempPlain');
    end;

    [Test]
    procedure B9_TempCard()
    var
        P: TestPage "RVQ B Temp Card";
        R: Text;
    begin
        Init(false);
        P.OpenEdit();
        R := 'open=' + Log.Take() + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        P.Edit().Invoke();
        R += ' edit=' + Log.Take() + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        Assert.AreEqual('open=[open agr(10000) agcr(10000)] no=10000 d=a view=[agr(10000) agcr(10000)] ed=No no=10000 d=a edit=[agr(10000) agcr(10000)] no=10000 d=a', R, 'B9_TempCard');
    end;

    local procedure ExtCell(WithSub: Boolean) R: Text
    var
        P: TestPage "RVQ E Host Ext";
    begin
        InitOne(WithSub);
        P.OpenEdit();
        P.GoToKey(10000);
        R := 'open=' + Log.Take();
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' d=' + P.Sub.Description.Value + ' read=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take();
    end;

    [Test]
    procedure E_ExtOnly_Empty()
    begin
        Assert.AreEqual('open=[h.agcr(10000) x.agcr() x.agcr() x.agcr() h.agcr(10000)] view=[x.agcr() h.agcr(10000)] d= read=[] edit=[x.agcr() h.agcr(10000)]', ExtCell(false), 'E_ExtOnly_Empty');
    end;

    [Test]
    procedure E_ExtOnly_Rows()
    begin
        Assert.AreEqual('open=[h.agcr(10000) x.agcr(s) h.agcr(10000)] view=[h.agcr(10000) x.agcr(s)] d=s read=[] edit=[h.agcr(10000) x.agcr(s)]', ExtCell(true), 'E_ExtOnly_Rows');
    end;

    [Test]
    procedure E_PageOnly_Empty()
    var
        P: TestPage "RVQ E Host Page";
        R: Text;
    begin
        InitOne(false);
        P.OpenEdit();
        P.GoToKey(10000);
        R := 'open=' + Log.Take();
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' d=' + P.Sub.Description.Value + ' read=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take();
        Assert.AreEqual('open=[h.agcr(10000) p.agcr() p.agcr() p.agcr() h.agcr(10000)] view=[p.agcr() h.agcr(10000)] d= read=[] edit=[p.agcr() h.agcr(10000)]', R, 'E_PageOnly_Empty');
    end;

    [Test]
    procedure E_Both_Empty()
    var
        P: TestPage "RVQ E Host Both";
        R: Text;
    begin
        InitOne(false);
        P.OpenEdit();
        P.GoToKey(10000);
        R := 'open=' + Log.Take();
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' d=' + P.Sub.Description.Value + ' read=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take();
        Assert.AreEqual('open=[h.agcr(10000) p.agcr() x.agcr() p.agcr() x.agcr() p.agcr() x.agcr() h.agcr(10000)] view=[p.agcr() x.agcr() h.agcr(10000)] d= read=[] edit=[p.agcr() x.agcr() h.agcr(10000)]', R, 'E_Both_Empty');
    end;

    [Test]
    procedure E_ExtCardPart_Empty()
    var
        P: TestPage "RVQ E Host CPart";
        R: Text;
    begin
        InitOne(false);
        P.OpenEdit();
        P.GoToKey(10000);
        R := 'open=' + Log.Take();
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' d=' + P.Sub.Description.Value + ' read=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take();
        Assert.AreEqual('open=[h.agcr(10000) x.agcr() x.agcr() h.agcr(10000)] view=[h.agcr(10000)] d= read=[] edit=[h.agcr(10000)]', R, 'E_ExtCardPart_Empty');
    end;

    [Test]
    procedure F7_PageCardPart_Empty()
    var
        P: TestPage "RVQ F Host PCPart";
        R: Text;
    begin
        InitOne(false);
        P.OpenEdit();
        P.GoToKey(10000);
        R := 'open=' + Log.Take();
        P.View().Invoke();
        R += ' view=' + Log.Take() + ' d=' + P.Sub.Description.Value + ' read=' + Log.Take();
        P.Edit().Invoke();
        R += ' edit=' + Log.Take();
        Assert.AreEqual('open=[h.agcr(10000) p.agcr() p.agcr() h.agcr(10000)] view=[h.agcr(10000)] d= read=[] edit=[h.agcr(10000)]', R, 'F7_PageCardPart_Empty');
    end;
}
