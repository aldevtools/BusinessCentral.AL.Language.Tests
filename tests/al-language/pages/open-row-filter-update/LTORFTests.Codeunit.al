// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: LTORFObjects.al
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts: a page stands on the row it opened on, a header control filters and calls CurrPage.Update(false). A kept row stays.
//   A dropped row gives the next row in view order, else the previous one. No row gives the new-row line. Back from the
//   empty view, 1, 3 and 21 rows stay on the new-row line, 41 and 55 rows return to the row from before.
// Method names: `<page><rows of the opening view>[S]_<move>`; S = the control is first set to the value it already has.
// Each text: `o=` open, `s=` same value, `m=` the move, `a=` the action, `b=` back to the opening view; each part is
//   `<triggers up to the value read>|<value>`, the triggers of the last read end the text.
// BC versions: 27 - 29

codeunit 60401 "LT ORF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT ORF Log";

    local procedure Part(Value: Text): Text
    begin
        // the value was read by the caller: the triggers of that read are in this part's log
        exit(Log.Take() + '|' + Value);
    end;

    local procedure Base(Rows: Integer; Same: Boolean; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORF Base";
        R: Text;
    begin
        Log.Start(Rows);
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value());
        if Same then begin
            P.SelCtl.SetValue(1);
            R += ' s=' + Part(P.NoCtl.Value());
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

    local procedure Saved(Rows: Integer; Same: Boolean; Move: Integer; Expected: Text)
    var
        P: TestPage "LT ORF Saved";
        R: Text;
    begin
        Log.Start(Rows);
        // leaves 1 as the saved value of the header control
        P.OpenEdit();
        P.SelCtl.SetValue(1);
        P.Close();
        Log.Take();
        P.OpenEdit();
        R := 'o=' + Part(P.NoCtl.Value());
        if Same then begin
            P.SelCtl.SetValue(1);
            R += ' s=' + Part(P.NoCtl.Value());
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

    // ByTest: the test fills a temporary table and hands it to the page; otherwise OnOpenPage fills it
    local procedure Sheet(Rows: Integer; ByTest: Boolean; Move: Integer; Expected: Text)
    var
        Source: Record "LT ORF Row" temporary;
        P: TestPage "LT ORF Sheet";
        Sh: Page "LT ORF Sheet";
        R: Text;
    begin
        Log.Start(Rows);
        if ByTest then begin
            Log.Fill(Source, Rows);
            P.Trap();
            Sh.SetData(Source);
            Sh.Run();
        end else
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
    procedure Base03_Empty()
    begin
        Base(3, false, 9, 'o=O;K1-3;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-3;K1;N;|');
    end;

    [Test]
    procedure Base03_Kept()
    begin
        Base(3, false, 2, 'o=O;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Base03_Next()
    begin
        Base(3, false, 3, 'o=O;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Base03_Previous()
    begin
        Base(3, false, 4, 'o=O;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Base03_Both()
    begin
        Base(3, false, 5, 'o=O;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Base21_Empty()
    begin
        Base(21, false, 9, 'o=O;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-20;K1;K20-21;N;|');
    end;

    [Test]
    procedure Base21_Kept()
    begin
        Base(21, false, 2, 'o=O;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Base21_Next()
    begin
        Base(21, false, 3, 'o=O;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Base21_Previous()
    begin
        Base(21, false, 4, 'o=O;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Base21_Both()
    begin
        Base(21, false, 5, 'o=O;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Base41_Empty()
    begin
        Base(41, false, 9, 'o=O;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure Base41_Kept()
    begin
        Base(41, false, 2, 'o=O;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Base41_Next()
    begin
        Base(41, false, 3, 'o=O;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Base41_Previous()
    begin
        Base(41, false, 4, 'o=O;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Base41_Both()
    begin
        Base(41, false, 5, 'o=O;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Base03S_Empty()
    begin
        Base(3, true, 9, 'o=O;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-3;K1;N;|');
    end;

    [Test]
    procedure Base03S_Kept()
    begin
        Base(3, true, 2, 'o=O;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Base03S_Next()
    begin
        Base(3, true, 3, 'o=O;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Base03S_Previous()
    begin
        Base(3, true, 4, 'o=O;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Base03S_Both()
    begin
        Base(3, true, 5, 'o=O;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Base21S_Empty()
    begin
        Base(21, true, 9, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-20;K1;K20-21;N;|');
    end;

    [Test]
    procedure Base21S_Kept()
    begin
        Base(21, true, 2, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Base21S_Next()
    begin
        Base(21, true, 3, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Base21S_Previous()
    begin
        Base(21, true, 4, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Base21S_Both()
    begin
        Base(21, true, 5, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Base41S_Empty()
    begin
        Base(41, true, 9, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure Base41S_Kept()
    begin
        Base(41, true, 2, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Base41S_Next()
    begin
        Base(41, true, 3, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Base41S_Previous()
    begin
        Base(41, true, 4, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Base41S_Both()
    begin
        Base(41, true, 5, 'o=O;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Saved03_Empty()
    begin
        Saved(3, false, 9, 'o=O1;K1-3;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-3;K1;N;|');
    end;

    [Test]
    procedure Saved03_Kept()
    begin
        Saved(3, false, 2, 'o=O1;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Saved03_Next()
    begin
        Saved(3, false, 3, 'o=O1;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Saved03_Previous()
    begin
        Saved(3, false, 4, 'o=O1;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Saved03_Both()
    begin
        Saved(3, false, 5, 'o=O1;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Saved55_Empty()
    begin
        Saved(55, false, 9, 'o=O1;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure Saved55_Kept()
    begin
        Saved(55, false, 2, 'o=O1;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Saved55_Next()
    begin
        Saved(55, false, 3, 'o=O1;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Saved55_Previous()
    begin
        Saved(55, false, 4, 'o=O1;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Saved55_Both()
    begin
        Saved(55, false, 5, 'o=O1;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Saved03S_Empty()
    begin
        Saved(3, true, 9, 'o=O1;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-3;K1;N;|');
    end;

    [Test]
    procedure Saved03S_Kept()
    begin
        Saved(3, true, 2, 'o=O1;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;K1-3;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-3;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Saved03S_Next()
    begin
        Saved(3, true, 3, 'o=O1;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Saved03S_Previous()
    begin
        Saved(3, true, 4, 'o=O1;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Saved03S_Both()
    begin
        Saved(3, true, 5, 'o=O1;K1-3;K1;|K001 s=V;v;K1-3;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure Saved55S_Empty()
    begin
        Saved(55, true, 9, 'o=O1;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1-20;K1;K20-40;|K001K1;');
    end;

    [Test]
    procedure Saved55S_Kept()
    begin
        Saved(55, true, 2, 'o=O1;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;K1-20;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1-20;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure Saved55S_Next()
    begin
        Saved(55, true, 3, 'o=O1;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure Saved55S_Previous()
    begin
        Saved(55, true, 4, 'o=O1;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure Saved55S_Both()
    begin
        Saved(55, true, 5, 'o=O1;K1-20;K1;|K001 s=V;v;K1-20;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SheetOpen01_Empty()
    begin
        Sheet(1, false, 9, 'o=O;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1;N;|');
    end;

    [Test]
    procedure SheetOpen01_Kept()
    begin
        Sheet(1, false, 2, 'o=O;K1;|K001 m=V;v;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure SheetOpen01_Next()
    begin
        Sheet(1, false, 3, 'o=O;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SheetOpen01_Previous()
    begin
        Sheet(1, false, 4, 'o=O;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SheetOpen01_Both()
    begin
        Sheet(1, false, 5, 'o=O;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SheetOpen03_Empty()
    begin
        Sheet(3, false, 9, 'o=O;K3-1;|K003 m=K3;V;v;N;N;| a=A;N;N;| b=V;v;K3;K3-1;N;|');
    end;

    [Test]
    procedure SheetOpen03_Kept()
    begin
        Sheet(3, false, 2, 'o=O;K3-1;|K003 m=K3;V;v;K3-1;A3-1;|K003 a=K3;K3;AK003;K3;K3-1;A3-1;|K003K3;');
    end;

    [Test]
    procedure SheetOpen03_Next()
    begin
        Sheet(3, false, 3, 'o=O;K3-1;|K003 m=K3;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SheetOpen03_Previous()
    begin
        Sheet(3, false, 4, 'o=O;K3-1;|K003 m=K3;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SheetOpen03_Both()
    begin
        Sheet(3, false, 5, 'o=O;K3-1;|K003 m=K3;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SheetOpen21_Empty()
    begin
        Sheet(21, false, 9, 'o=O;K21-1;|K021 m=K21;V;v;N;N;| a=A;N;N;| b=V;v;K21;K21-1;N;|');
    end;

    [Test]
    procedure SheetOpen21_Kept()
    begin
        Sheet(21, false, 2, 'o=O;K21-1;|K021 m=K21;V;v;K21-1;K21;K1;A3-1;|K021 a=K21;K21;AK021;K21;K21-1;K21;K1;A3-1;|K021K21;');
    end;

    [Test]
    procedure SheetOpen21_Next()
    begin
        Sheet(21, false, 3, 'o=O;K21-1;|K021 m=K21;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SheetOpen21_Previous()
    begin
        Sheet(21, false, 4, 'o=O;K21-1;|K021 m=K21;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SheetOpen21_Both()
    begin
        Sheet(21, false, 5, 'o=O;K21-1;|K021 m=K21;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SheetTest01_Empty()
    begin
        Sheet(1, true, 9, 'o=O;K1;|K001 m=V;v;N;N;| a=A;N;N;| b=V;v;K1;K1;N;|');
    end;

    [Test]
    procedure SheetTest01_Kept()
    begin
        Sheet(1, true, 2, 'o=O;K1;|K001 m=V;v;K1;A3-1;|K001 a=K1;K1;AK001;K1;K1;A3-1;|K001K1;');
    end;

    [Test]
    procedure SheetTest01_Next()
    begin
        Sheet(1, true, 3, 'o=O;K1;|K001 m=V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SheetTest01_Previous()
    begin
        Sheet(1, true, 4, 'o=O;K1;|K001 m=V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SheetTest01_Both()
    begin
        Sheet(1, true, 5, 'o=O;K1;|K001 m=V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SheetTest03_Empty()
    begin
        Sheet(3, true, 9, 'o=O;K3-1;|K003 m=K3;V;v;N;N;| a=A;N;N;| b=V;v;K3;K3-1;N;|');
    end;

    [Test]
    procedure SheetTest03_Kept()
    begin
        Sheet(3, true, 2, 'o=O;K3-1;|K003 m=K3;V;v;K3-1;A3-1;|K003 a=K3;K3;AK003;K3;K3-1;A3-1;|K003K3;');
    end;

    [Test]
    procedure SheetTest03_Next()
    begin
        Sheet(3, true, 3, 'o=O;K3-1;|K003 m=K3;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SheetTest03_Previous()
    begin
        Sheet(3, true, 4, 'o=O;K3-1;|K003 m=K3;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SheetTest03_Both()
    begin
        Sheet(3, true, 5, 'o=O;K3-1;|K003 m=K3;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;

    [Test]
    procedure SheetTest21_Empty()
    begin
        Sheet(21, true, 9, 'o=O;K21-1;|K021 m=K21;V;v;N;N;| a=A;N;N;| b=V;v;K21;K21-1;N;|');
    end;

    [Test]
    procedure SheetTest21_Kept()
    begin
        Sheet(21, true, 2, 'o=O;K21-1;|K021 m=K21;V;v;K21-1;K21;K1;A3-1;|K021 a=K21;K21;AK021;K21;K21-1;K21;K1;A3-1;|K021K21;');
    end;

    [Test]
    procedure SheetTest21_Next()
    begin
        Sheet(21, true, 3, 'o=O;K21-1;|K021 m=K21;V;v;P1-3;P1;|P001 a=P1;AP001;P1;P1-3;P1;|P001');
    end;

    [Test]
    procedure SheetTest21_Previous()
    begin
        Sheet(21, true, 4, 'o=O;K21-1;|K021 m=K21;V;v;A3-1;|A003 a=A3;A3;AA003;A3;A3-1;|A003A3;');
    end;

    [Test]
    procedure SheetTest21_Both()
    begin
        Sheet(21, true, 5, 'o=O;K21-1;|K021 m=K21;V;v;Q1-3;Q1;B3-1;|Q001 a=Q1;Q1;AQ001;Q1;Q1-3;Q1;B3-1;|Q001Q1;');
    end;
}
