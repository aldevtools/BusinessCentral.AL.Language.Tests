// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: LTORVObjects.al, LTORFObjects.al (table "LT ORF Row")
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts: the steps of "LT ORF Tests" (60401) with one setting or the starting position changed, 3 and 41 rows.
// Method names: `<variant><rows of the opening view>_<move>`. NoDI = no DelayedInsert; Curr = OnAfterGetCurrRecord added;
//   CurrOnly = OnAfterGetCurrRecord instead of OnAfterGetRecord; NoNew = no OnNewRecord; SaveRec = CurrPage.SaveRecord
//   before the Update; UpdTrue = CurrPage.Update(true); View = OpenView; Mid = OnOpenPage stands on the middle row;
//   GoTo = the test goes to the middle row with GoToKey first.
// Each text: `o=` open, `g=` GoToKey, `m=` the move, `a=` the action, `b=` back to the opening view; each part is
//   `<triggers up to the value read>|<value>`, the triggers of the last read end the text.
// BC versions: 27 - 29

codeunit 60577 "LT ORV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORV Log";

    local procedure Part(Value: Text): Text
    begin
        // the value was read by the caller: the triggers of that read are in this part's log
        exit(Log.Take() + '|' + Value);
    end;

    // Mode: '' with 'view' (OpenView) and 'goto' (GoToKey first) acting here, the others in the page
    local procedure Base(Mode: Text; Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORV Base";
        R: Text;
    begin
        Log.Start(Rows, Mode);
        if Mode = 'view' then
            P.OpenView()
        else
            P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value());
        if Mode = 'goto' then begin
            P.GoToKey(Log.MiddleRow());
            R += ' g=' + Part(P.NoCtl.Value());
        end;
        P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value());
        P.Act.Invoke();
        R += ' a=' + Part(P.NoCtl.Value());
        if Move = 9 then begin
            P.SelCtl.SetValue(1);
            R += ' b=' + Part(P.NoCtl.Value());
        end;
        P.Close();
        Assert.AreEqual(Expected, R + Log.Take(), 'triggers and rows');
    end;

    local procedure NoDI(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORV NoDI";
        R: Text;
    begin
        Log.Start(Rows, '');
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value());
        P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value());
        P.Act.Invoke();
        R += ' a=' + Part(P.NoCtl.Value());
        if Move = 9 then begin
            P.SelCtl.SetValue(1);
            R += ' b=' + Part(P.NoCtl.Value());
        end;
        P.Close();
        Assert.AreEqual(Expected, R + Log.Take(), 'triggers and rows');
    end;

    local procedure Curr(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORV Curr";
        R: Text;
    begin
        Log.Start(Rows, '');
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value());
        P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value());
        P.Act.Invoke();
        R += ' a=' + Part(P.NoCtl.Value());
        if Move = 9 then begin
            P.SelCtl.SetValue(1);
            R += ' b=' + Part(P.NoCtl.Value());
        end;
        P.Close();
        Assert.AreEqual(Expected, R + Log.Take(), 'triggers and rows');
    end;

    local procedure CurrOnly(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORV CurrOnly";
        R: Text;
    begin
        Log.Start(Rows, '');
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value());
        P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value());
        P.Act.Invoke();
        R += ' a=' + Part(P.NoCtl.Value());
        if Move = 9 then begin
            P.SelCtl.SetValue(1);
            R += ' b=' + Part(P.NoCtl.Value());
        end;
        P.Close();
        Assert.AreEqual(Expected, R + Log.Take(), 'triggers and rows');
    end;

    local procedure NoNew(Rows: Integer; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORV NoNew";
        R: Text;
    begin
        Log.Start(Rows, '');
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value());
        P.SelCtl.SetValue(Move);
        R += ' m=' + Part(P.NoCtl.Value());
        P.Act.Invoke();
        R += ' a=' + Part(P.NoCtl.Value());
        if Move = 9 then begin
            P.SelCtl.SetValue(1);
            R += ' b=' + Part(P.NoCtl.Value());
        end;
        P.Close();
        Assert.AreEqual(Expected, R + Log.Take(), 'triggers and rows');
    end;

    [Test]
    procedure NoDI03_Empty()
    begin
        NoDI(3, 9, 'o=O;K1-3;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-3;K1;N;|');
    end;

    [Test]
    procedure NoDI03_Kept()
    begin
        NoDI(3, 2, 'o=O;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure NoDI03_Next()
    begin
        NoDI(3, 3, 'o=O;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure NoDI03_Previous()
    begin
        NoDI(3, 4, 'o=O;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure NoDI03_Both()
    begin
        NoDI(3, 5, 'o=O;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure NoDI41_Empty()
    begin
        NoDI(41, 9, 'o=O;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure NoDI41_Kept()
    begin
        NoDI(41, 2, 'o=O;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure NoDI41_Next()
    begin
        NoDI(41, 3, 'o=O;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure NoDI41_Previous()
    begin
        NoDI(41, 4, 'o=O;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure NoDI41_Both()
    begin
        NoDI(41, 5, 'o=O;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Curr03_Empty()
    begin
        Curr(3, 9, 'o=O;K1-3;K1;K1;CK001;|K001 m=V;v;N;C;N;C;| a=A;N;C;N;C;| b=V;v;K1;K1-3;K1;K1;CK001;N;C;|');
    end;

    [Test]
    procedure Curr03_Kept()
    begin
        Curr(3, 2, 'o=O;K1-3;K1;K1;CK001;|K001 m=V;v;K1-3;K1;A3-1;K1;K1;CK001;|K001 a=K1;AK001;K1;K1-3;K1;A3-1;K1;K1;CK001;|K001');
    end;

    [Test]
    procedure Curr03_Next()
    begin
        Curr(3, 3, 'o=O;K1-3;K1;K1;CK001;|K001 m=V;v;P1-3;P1;P1;CP001;|P001 a=P1;AP001;P1;P1-3;P1;P1;CP001;|P001');
    end;

    [Test]
    procedure Curr03_Previous()
    begin
        Curr(3, 4, 'o=O;K1-3;K1;K1;CK001;|K001 m=V;v;A3-1;A3;A3;CA003;|A003 a=A3;AA003;A3;A3-1;A3;A3;CA003;|A003');
    end;

    [Test]
    procedure Curr03_Both()
    begin
        Curr(3, 5, 'o=O;K1-3;K1;K1;CK001;|K001 m=V;v;Q1-3;Q1;B3-1;Q1;Q1;CQ001;|Q001 a=Q1;AQ001;Q1;Q1-3;Q1;B3-1;Q1;Q1;CQ001;|Q001');
    end;

    [Test]
    procedure Curr41_Empty()
    begin
        Curr(41, 9, 'o=O;K1-20;K1;K1;CK001;|K001 m=V;v;N;C;N;C;| a=A;N;C;N;C;| b=V;v;K1;K1-20;K1;K20-40;K1;K1;CK001;|K001');
    end;

    [Test]
    procedure Curr41_Kept()
    begin
        Curr(41, 2, 'o=O;K1-20;K1;K1;CK001;|K001 m=V;v;K1-20;K1;A3-1;K1;K1;CK001;|K001 a=K1;AK001;K1;K1-20;K1;A3-1;K1;K1;CK001;|K001');
    end;

    [Test]
    procedure Curr41_Next()
    begin
        Curr(41, 3, 'o=O;K1-20;K1;K1;CK001;|K001 m=V;v;P1-3;P1;P1;CP001;|P001 a=P1;AP001;P1;P1-3;P1;P1;CP001;|P001');
    end;

    [Test]
    procedure Curr41_Previous()
    begin
        Curr(41, 4, 'o=O;K1-20;K1;K1;CK001;|K001 m=V;v;A3-1;A3;A3;CA003;|A003 a=A3;AA003;A3;A3-1;A3;A3;CA003;|A003');
    end;

    [Test]
    procedure Curr41_Both()
    begin
        Curr(41, 5, 'o=O;K1-20;K1;K1;CK001;|K001 m=V;v;Q1-3;Q1;B3-1;Q1;Q1;CQ001;|Q001 a=Q1;AQ001;Q1;Q1-3;Q1;B3-1;Q1;Q1;CQ001;|Q001');
    end;

    [Test]
    procedure CurrOnly03_Empty()
    begin
        CurrOnly(3, 9, 'o=O;CK001;|K001 m=V;v;N;C;N;C;| a=A;N;C;N;C;| b=V;v;CK001;N;C;|');
    end;

    [Test]
    procedure CurrOnly03_Kept()
    begin
        CurrOnly(3, 2, 'o=O;CK001;|K001 m=V;v;CK001;|K001 a=AK001;CK001;|K001');
    end;

    [Test]
    procedure CurrOnly03_Next()
    begin
        CurrOnly(3, 3, 'o=O;CK001;|K001 m=V;v;CP001;|P001 a=AP001;CP001;|P001');
    end;

    [Test]
    procedure CurrOnly03_Previous()
    begin
        CurrOnly(3, 4, 'o=O;CK001;|K001 m=V;v;CA003;|A003 a=AA003;CA003;|A003');
    end;

    [Test]
    procedure CurrOnly03_Both()
    begin
        CurrOnly(3, 5, 'o=O;CK001;|K001 m=V;v;CQ001;|Q001 a=AQ001;CQ001;|Q001');
    end;

    [Test]
    procedure CurrOnly41_Empty()
    begin
        CurrOnly(41, 9, 'o=O;CK001;|K001 m=V;v;N;C;N;C;| a=A;N;C;N;C;| b=V;v;CK001;|K001');
    end;

    [Test]
    procedure CurrOnly41_Kept()
    begin
        CurrOnly(41, 2, 'o=O;CK001;|K001 m=V;v;CK001;|K001 a=AK001;CK001;|K001');
    end;

    [Test]
    procedure CurrOnly41_Next()
    begin
        CurrOnly(41, 3, 'o=O;CK001;|K001 m=V;v;CP001;|P001 a=AP001;CP001;|P001');
    end;

    [Test]
    procedure CurrOnly41_Previous()
    begin
        CurrOnly(41, 4, 'o=O;CK001;|K001 m=V;v;CA003;|A003 a=AA003;CA003;|A003');
    end;

    [Test]
    procedure CurrOnly41_Both()
    begin
        CurrOnly(41, 5, 'o=O;CK001;|K001 m=V;v;CQ001;|Q001 a=AQ001;CQ001;|Q001');
    end;

    [Test]
    procedure NoNew03_Empty()
    begin
        NoNew(3, 9, 'o=O;K1-3;K1;|K001 m=V;v;| a=A;| b=V;v;K1;K1-3;K1;|');
    end;

    [Test]
    procedure NoNew03_Kept()
    begin
        NoNew(3, 2, 'o=O;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure NoNew03_Next()
    begin
        NoNew(3, 3, 'o=O;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure NoNew03_Previous()
    begin
        NoNew(3, 4, 'o=O;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure NoNew03_Both()
    begin
        NoNew(3, 5, 'o=O;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure NoNew41_Empty()
    begin
        NoNew(41, 9, 'o=O;K1-20;K1;|K001 m=V;v;| a=A;| b=V;v;K1;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure NoNew41_Kept()
    begin
        NoNew(41, 2, 'o=O;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure NoNew41_Next()
    begin
        NoNew(41, 3, 'o=O;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure NoNew41_Previous()
    begin
        NoNew(41, 4, 'o=O;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure NoNew41_Both()
    begin
        NoNew(41, 5, 'o=O;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SaveRec03_Empty()
    begin
        Base('saverec', 3, 9, 'o=O;K1-3;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1-3;K1;|K001');
    end;

    [Test]
    procedure SaveRec03_Kept()
    begin
        Base('saverec', 3, 2, 'o=O;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure SaveRec03_Next()
    begin
        Base('saverec', 3, 3, 'o=O;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SaveRec03_Previous()
    begin
        Base('saverec', 3, 4, 'o=O;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SaveRec03_Both()
    begin
        Base('saverec', 3, 5, 'o=O;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SaveRec41_Empty()
    begin
        Base('saverec', 41, 9, 'o=O;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure SaveRec41_Kept()
    begin
        Base('saverec', 41, 2, 'o=O;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure SaveRec41_Next()
    begin
        Base('saverec', 41, 3, 'o=O;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SaveRec41_Previous()
    begin
        Base('saverec', 41, 4, 'o=O;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SaveRec41_Both()
    begin
        Base('saverec', 41, 5, 'o=O;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure UpdTrue03_Empty()
    begin
        Base('updtrue', 3, 9, 'o=O;K1-3;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1-3;K1;|K001');
    end;

    [Test]
    procedure UpdTrue03_Kept()
    begin
        Base('updtrue', 3, 2, 'o=O;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure UpdTrue03_Next()
    begin
        Base('updtrue', 3, 3, 'o=O;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure UpdTrue03_Previous()
    begin
        Base('updtrue', 3, 4, 'o=O;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure UpdTrue03_Both()
    begin
        Base('updtrue', 3, 5, 'o=O;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure UpdTrue41_Empty()
    begin
        Base('updtrue', 41, 9, 'o=O;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure UpdTrue41_Kept()
    begin
        Base('updtrue', 41, 2, 'o=O;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure UpdTrue41_Next()
    begin
        Base('updtrue', 41, 3, 'o=O;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure UpdTrue41_Previous()
    begin
        Base('updtrue', 41, 4, 'o=O;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure UpdTrue41_Both()
    begin
        Base('updtrue', 41, 5, 'o=O;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure View03_Empty()
    begin
        Base('view', 3, 9, 'o=O;K1-3;K1;|K001 m=V;v;| a=A;| b=V;v;K1-3;K1;|K001');
    end;

    [Test]
    procedure View03_Kept()
    begin
        Base('view', 3, 2, 'o=O;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure View03_Next()
    begin
        Base('view', 3, 3, 'o=O;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure View03_Previous()
    begin
        Base('view', 3, 4, 'o=O;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure View03_Both()
    begin
        Base('view', 3, 5, 'o=O;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure View41_Empty()
    begin
        Base('view', 41, 9, 'o=O;K1-20;K1;|K001 m=V;v;| a=A;| b=V;v;K1-20;K1;|K001');
    end;

    [Test]
    procedure View41_Kept()
    begin
        Base('view', 41, 2, 'o=O;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure View41_Next()
    begin
        Base('view', 41, 3, 'o=O;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure View41_Previous()
    begin
        Base('view', 41, 4, 'o=O;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure View41_Both()
    begin
        Base('view', 41, 5, 'o=O;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Mid03_Empty()
    begin
        Base('mid', 3, 9, 'o=O;K2-3;K2-1;|K002 m=K2;V;v;N;N;| a=A;N;N;| b=V;v;K2;K2-3;K2-1;N;|');
    end;

    [Test]
    procedure Mid03_Kept()
    begin
        Base('mid', 3, 2, 'o=O;K2-3;K2-1;|K002 m=K2;V;v;K2-3;K2-1;A3-1;|K002 a=K2;K2;AK002;K2;K2-3;K2-1;A3-1;|K002K2;');
    end;

    [Test]
    procedure Mid03_Next()
    begin
        Base('mid', 3, 3, 'o=O;K2-3;K2-1;|K002 m=K2;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Mid03_Previous()
    begin
        Base('mid', 3, 4, 'o=O;K2-3;K2-1;|K002 m=K2;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Mid03_Both()
    begin
        Base('mid', 3, 5, 'o=O;K2-3;K2-1;|K002 m=K2;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Mid41_Empty()
    begin
        Base('mid', 41, 9, 'o=O;K21-40;K21-1;|K021 m=K21;V;v;N;N;| a=A;N;N;| b=V;v;K21;K21-40;K21-1;|K021K21;');
    end;

    [Test]
    procedure Mid41_Kept()
    begin
        Base('mid', 41, 2, 'o=O;K21-40;K21-1;|K021 m=K21;V;v;K21-40;K21-1;|K021 a=K21;K21;AK021;K21;K21-40;K21-1;|K021K21;');
    end;

    [Test]
    procedure Mid41_Next()
    begin
        Base('mid', 41, 3, 'o=O;K21-40;K21-1;|K021 m=K21;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Mid41_Previous()
    begin
        Base('mid', 41, 4, 'o=O;K21-40;K21-1;|K021 m=K21;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Mid41_Both()
    begin
        Base('mid', 41, 5, 'o=O;K21-40;K21-1;|K021 m=K21;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure GoTo03_Empty()
    begin
        Base('goto', 3, 9, 'o=O;K1-3;K1;|K001 g=|K002 m=K2;V;v;N;N;| a=A;N;N;| b=V;v;K2;K2-3;K2-1;N;|');
    end;

    [Test]
    procedure GoTo03_Kept()
    begin
        Base('goto', 3, 2, 'o=O;K1-3;K1;|K001 g=|K002 m=K2;V;v;K2-3;K2-1;A3-1;|K002 a=K2;K2;AK002;K2;K2-3;K2-1;A3-1;|K002K2;');
    end;

    [Test]
    procedure GoTo03_Next()
    begin
        Base('goto', 3, 3, 'o=O;K1-3;K1;|K001 g=|K002 m=K2;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure GoTo03_Previous()
    begin
        Base('goto', 3, 4, 'o=O;K1-3;K1;|K001 g=|K002 m=K2;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure GoTo03_Both()
    begin
        Base('goto', 3, 5, 'o=O;K1-3;K1;|K001 g=|K002 m=K2;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure GoTo41_Empty()
    begin
        Base('goto', 41, 9, 'o=O;K1-20;K1;|K001 g=K19-40;|K021 m=K21;V;v;N;N;| a=A;N;N;| b=V;v;K21;K21-40;K21-1;|K021K21;');
    end;

    [Test]
    procedure GoTo41_Kept()
    begin
        Base('goto', 41, 2, 'o=O;K1-20;K1;|K001 g=K19-40;|K021 m=K21;V;v;K21-40;K21-1;|K021 a=K21;K21;AK021;K21;K21-40;K21-1;|K021K21;');
    end;

    [Test]
    procedure GoTo41_Next()
    begin
        Base('goto', 41, 3, 'o=O;K1-20;K1;|K001 g=K19-40;|K021 m=K21;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure GoTo41_Previous()
    begin
        Base('goto', 41, 4, 'o=O;K1-20;K1;|K001 g=K19-40;|K021 m=K21;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure GoTo41_Both()
    begin
        Base('goto', 41, 5, 'o=O;K1-20;K1;|K001 g=K19-40;|K021 m=K21;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;
}
