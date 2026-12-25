// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared here and in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: a too long entry, or one that fits, on a list or a list part whose view holds no row (a filter,
//   the part link), and on a ConfirmationDialog over a temporary table. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows.
codeunit 90888 "LT OVN View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "LT OVH Row";
        Head: Record "LT OVH Head";
        Log: Codeunit "LT OVH Log";
        R: Text;
        Assert: Codeunit Assert;
        Small: Record "LT OVH Small";
        VLine: Record "LT OVH VLine";

    local procedure AddRow(No: Code[10]; Doc: Code[10])
    begin
        Clear(Row);
        Row."No." := No;
        Row.Doc := Doc;
        Row.Insert();
    end;

    local procedure AddHead(No: Code[10])
    begin
        Clear(Head);
        Head."No." := No;
        Head.Insert();
    end;

    local procedure Seed()
    var
        NumKey: Record "LT OVH Num Key";
        TextKey: Record "LT OVH Text Key";
    begin
        R := '';
        Small.DeleteAll();
        Row.Reset();
        Row.DeleteAll();
        Head.DeleteAll();
        NumKey.DeleteAll();
        TextKey.DeleteAll();
        AddHead('H1');
        AddHead('H2');
        AddRow('B1', 'B');
        AddRow('B2', 'B');
        AddRow('K1', 'H1');
        AddRow('K2', 'H1');
        AddRow('K3', 'H1');
        AddRow('K4', 'H1');
        AddRow('K5', 'H2');
        NumKey."No." := '1';
        NumKey.Insert();
        TextKey."No." := 'T1';
        TextKey.Insert();
        VLine.DeleteAll();
        VLine.HNo := 'H1';
        VLine.LineNo := 10000;
        VLine.Insert();
        Clear(Small);
        Small."No." := '1';
        Small.Insert();
        Commit();
        Log.Clear();
    end;

    [Test]
    procedure T4_LEditF_T_Long()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=abcd c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', R.Trim(), 'T4_LEditF_T_Long');
    end;

    [Test]
    procedure T4_LEditF_T_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_LEditF_T_Int');
    end;

    [Test]
    procedure T4_LEditF_C_Long()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=ABCD c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: ABCD', R.Trim(), 'T4_LEditF_C_Long');
    end;

    [Test]
    procedure T4_LEditF_C_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_LEditF_C_Int');
    end;

    [Test]
    procedure T4_LEditF_T_Fit()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue('a'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=a c1=ok', R.Trim(), 'T4_LEditF_T_Fit');
    end;

    [Test]
    procedure T4_LNewF_T_Long()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenNew();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=abcd c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', R.Trim(), 'T4_LNewF_T_Long');
    end;

    [Test]
    procedure T4_LNewF_T_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenNew();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_LNewF_T_Int');
    end;

    [Test]
    procedure T4_LNewF_C_Long()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenNew();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=ABCD c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: ABCD', R.Trim(), 'T4_LNewF_C_Long');
    end;

    [Test]
    procedure T4_LNewF_C_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenNew();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_LNewF_C_Int');
    end;

    [Test]
    procedure T4_LNewF_T_Fit()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenNew();
        P.Filter.SetFilter("No.", 'ZZ');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue('a'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=a c1=ok', R.Trim(), 'T4_LNewF_T_Fit');
    end;

    [Test]
    procedure T4_PLink_T_Long()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Clear();
        asserterror
        begin
            P.Lines.T.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.T.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=abcd c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', R.Trim(), 'T4_PLink_T_Long');
    end;

    [Test]
    procedure T4_PLink_T_Int()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Clear();
        asserterror
        begin
            P.Lines.T.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.T.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_PLink_T_Int');
    end;

    [Test]
    procedure T4_PLink_C_Long()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Clear();
        asserterror
        begin
            P.Lines.C.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=ABCD c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: ABCD', R.Trim(), 'T4_PLink_C_Long');
    end;

    [Test]
    procedure T4_PLink_C_Int()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Clear();
        asserterror
        begin
            P.Lines.C.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_PLink_C_Int');
    end;

    [Test]
    procedure T4_PLink_T_Fit()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Clear();
        asserterror
        begin
            P.Lines.T.SetValue('a'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.T.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=a c1=ok', R.Trim(), 'T4_PLink_T_Fit');
    end;

    [Test]
    procedure T4_PFilt_T_Long()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.Filter.SetFilter(LineNo, '99');
        Log.Clear();
        asserterror
        begin
            P.Lines.T.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.T.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=abcd c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', R.Trim(), 'T4_PFilt_T_Long');
    end;

    [Test]
    procedure T4_PFilt_T_Int()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.Filter.SetFilter(LineNo, '99');
        Log.Clear();
        asserterror
        begin
            P.Lines.T.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.T.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_PFilt_T_Int');
    end;

    [Test]
    procedure T4_PFilt_C_Long()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.Filter.SetFilter(LineNo, '99');
        Log.Clear();
        asserterror
        begin
            P.Lines.C.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=ABCD c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: ABCD', R.Trim(), 'T4_PFilt_C_Long');
    end;

    [Test]
    procedure T4_PFilt_C_Int()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.Filter.SetFilter(LineNo, '99');
        Log.Clear();
        asserterror
        begin
            P.Lines.C.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=12345 c1=The length of the string is 5, but it must be less than or equal to 2 characters. Value: 12345', R.Trim(), 'T4_PFilt_C_Int');
    end;

    [Test]
    procedure T4_PFilt_T_Fit()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H1');
        P.Lines.Filter.SetFilter(LineNo, '99');
        Log.Clear();
        asserterror
        begin
            P.Lines.T.SetValue('a'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.Lines.T.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set=ok v=a c1=ok', R.Trim(), 'T4_PFilt_T_Fit');
    end;

    [Test]
    procedure T4_DlgFlag0_OpenNew_Fit()
    var
        P: TestPage "LT OVH Dlg Flag0";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('a'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('a'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=The row does not exist on the TestPage. set2=The row does not exist on the TestPage. v=| c1=ok', R.Trim(), 'T4_DlgFlag0_OpenNew_Fit');
    end;

    [Test]
    procedure T4_DlgFlag0_OpenNew_Long()
    var
        P: TestPage "LT OVH Dlg Flag0";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('abcd'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('abcd'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=The row does not exist on the TestPage. set2=The row does not exist on the TestPage. v=| c1=ok', R.Trim(), 'T4_DlgFlag0_OpenNew_Long');
    end;

    [Test]
    procedure T4_DlgFlag1_OpenNew_Fit()
    var
        P: TestPage "LT OVH Dlg Flag1";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('a'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('a'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=ok set2=ok v=a|A c1=ok', R.Trim(), 'T4_DlgFlag1_OpenNew_Fit');
    end;

    [Test]
    procedure T4_DlgFlag1_OpenNew_Long()
    var
        P: TestPage "LT OVH Dlg Flag1";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('abcd'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('abcd'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=ok set2=ok v=abcd|ABCD c1=One or more errors occurred while closing the page.\\The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', R.Trim(), 'T4_DlgFlag1_OpenNew_Long');
    end;

    [Test]
    procedure T4_DlgType0_OpenNew_Fit()
    var
        P: TestPage "LT OVH Dlg Type0";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('a'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('a'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=The row does not exist on the TestPage. set2=The row does not exist on the TestPage. v=| c1=ok', R.Trim(), 'T4_DlgType0_OpenNew_Fit');
    end;

    [Test]
    procedure T4_DlgType0_OpenNew_Long()
    var
        P: TestPage "LT OVH Dlg Type0";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('abcd'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('abcd'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=The row does not exist on the TestPage. set2=The row does not exist on the TestPage. v=| c1=ok', R.Trim(), 'T4_DlgType0_OpenNew_Long');
    end;

    [Test]
    procedure T4_DlgType1_OpenNew_Fit()
    var
        P: TestPage "LT OVH Dlg Type1";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('a'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('a'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=ok set2=ok v=a|A c1=ok', R.Trim(), 'T4_DlgType1_OpenNew_Fit');
    end;

    [Test]
    procedure T4_DlgType1_OpenNew_Long()
    var
        P: TestPage "LT OVH Dlg Type1";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P.Name.SetValue('abcd'); R += ' set1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set1');
        asserterror
        begin
            P.C.SetValue('abcd'); R += ' set2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set2');
        asserterror
        begin
            R += ' v=' + P.Name.Value() + '|' + P.C.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        Assert.AreEqual('set1=ok set2=ok v=abcd|ABCD c1=One or more errors occurred while closing the page.\\The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd', R.Trim(), 'T4_DlgType1_OpenNew_Long');
    end;

    [Test]
    procedure T4_Rows_LEmpty_Long()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small.DeleteAll();
        Commit();
        P.OpenEdit();
        R += ' n=' + Format(Small.Count());
        asserterror
        begin
            P.PT.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        R += ' n=' + Format(Small.Count());
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        R += ' n=' + Format(Small.Count());
        Assert.AreEqual('n=0 set=ok n=1 c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd n=1', R.Trim(), 'T4_Rows_LEmpty_Long');
    end;

    [Test]
    procedure T4_Rows_LEmpty_Fit()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small.DeleteAll();
        Commit();
        P.OpenEdit();
        R += ' n=' + Format(Small.Count());
        asserterror
        begin
            P.PT.SetValue('a'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        R += ' n=' + Format(Small.Count());
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        R += ' n=' + Format(Small.Count());
        Assert.AreEqual('n=0 set=ok n=1 c1=ok n=1', R.Trim(), 'T4_Rows_LEmpty_Fit');
    end;

    [Test]
    procedure T4_Rows_PartLink_Long()
    var
        P: TestPage "LT OVH VHost";
    begin
        Seed();
        P.OpenEdit();
        P.GoToKey('H2');
        VLine.SetRange(HNo, 'H2');
        R += ' n=' + Format(VLine.Count());
        asserterror
        begin
            P.Lines.T.SetValue('abcd'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        R += ' n=' + Format(VLine.Count());
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        R += ' n=' + Format(VLine.Count());
        Assert.AreEqual('n=0 set=ok n=1 c1=The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd n=1', R.Trim(), 'T4_Rows_PartLink_Long');
    end;

    local procedure Ended(Phase: Text)
    var
        T: Text;
    begin
        T := GetLastErrorText();
        if T = 'NOERR' then
            exit;
        R += ' ' + Phase + '=' + T;
        ClearLastError();
    end;
}

table 90905 "LT OVH VLine"
{
    fields
    {
        field(1; HNo; Code[10]) { }
        field(2; LineNo; Integer) { }
        field(3; T; Text[2]) { }
        field(4; C; Code[2]) { }
    }
    keys { key(PK; HNo, LineNo) { Clustered = true; } }
}

table 90906 "LT OVH Dlg"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[2]) { }
        field(3; C; Code[2]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 90907 "LT OVH Tmp"
{
    TableType = Temporary;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[2]) { }
        field(3; C; Code[2]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 90894 "LT OVH VLines"
{
    PageType = ListPart;
    SourceTable = "LT OVH VLine";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(G)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(T; Rec.T) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
            }
        }
    }
}

page 90895 "LT OVH VHost"
{
    PageType = Card;
    SourceTable = "LT OVH Head";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
                field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "LT OVH VLines") { ApplicationArea = All; SubPageLink = HNo = field("No."); }
        }
    }
}

page 90896 "LT OVH Dlg Flag0"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVH Dlg";
    ApplicationArea = All;
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
        }
    }
}

page 90897 "LT OVH Dlg Flag1"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVH Dlg";
    ApplicationArea = All;
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
        }
    }
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'R1';
        Rec.Name := 'r1';
        Rec.Insert();
    end;
}

page 90898 "LT OVH Dlg Type0"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVH Tmp";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
        }
    }
}

page 90899 "LT OVH Dlg Type1"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVH Tmp";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
        }
    }
    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'R1';
        Rec.Name := 'r1';
        Rec.Insert();
    end;
}
