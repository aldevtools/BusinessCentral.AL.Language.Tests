// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures used: WithOnObjectsFixtures.al, test codeunit 86031, Library Assert
// Probe: measured on a BC 28.5 service tier with a standalone app; every expected value is what that tier produced.
// Facts: name resolution inside "with" on a subject that is not a record (codeunit, report, page, xmlport, query, TestPage,
// interface) and nested with other subjects: a member of the subject's type wins over a local, parameter, global or
// procedure of the caller, also without parentheses; a name the subject does not have binds as usual.
// Not measured: other BC versions, Target = OnPrem-only types.
codeunit 86031 "WOBNames"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        GlobalName: Text;
        NoCol: Text;

    local procedure ProcName(): Text
    begin
        exit('caller');
    end;

    local procedure CallerOnly(): Text
    begin
        exit('calleronly');
    end;

    [Test]
    procedure N01_CuLocalVarBare()
    var
        C: Codeunit "WOBSub";
        LocalName: Text;
        R: Text;
    begin
        LocalName := 'local';
        with C do
            R := LocalName;
        Assert.AreEqual('subject', R, 'N01');
    end;

    [Test]
    procedure N02_CuLocalVarParen()
    var
        C: Codeunit "WOBSub";
        LocalName: Text;
        R: Text;
    begin
        LocalName := 'local';
        with C do
            R := LocalName();
        Assert.AreEqual('subject', R, 'N02');
    end;

    [Test]
    procedure N03_CuParameterBare()
    begin
        Assert.AreEqual('subject', ParamCase('param'), 'N03');
    end;

    local procedure ParamCase(ParamName: Text) R: Text
    var
        C: Codeunit "WOBSub";
    begin
        with C do
            R := ParamName;
    end;

    [Test]
    procedure N04_CuGlobalVarBare()
    var
        C: Codeunit "WOBSub";
        R: Text;
    begin
        GlobalName := 'global';
        with C do
            R := GlobalName;
        Assert.AreEqual('subject', R, 'N04');
    end;

    [Test]
    procedure N05_CuCallerProcedure()
    var
        C: Codeunit "WOBSub";
        R: Text;
    begin
        with C do
            R := ProcName() + '/' + ProcName;
        Assert.AreEqual('subject/subject', R, 'N05');
    end;

    [Test]
    procedure N06_CuMemberBuiltinNameAbs()
    var
        C: Codeunit "WOBSub";
        R: Integer;
    begin
        with C do
            R := Abs(-3);
        Assert.AreEqual('999', Format(R), 'N06');
    end;

    [Test]
    procedure N07_CuFallThroughToCaller()
    var
        C: Codeunit "WOBSub";
        LocalOnly: Text;
        R: Text;
    begin
        LocalOnly := 'localonly';
        GlobalName := 'global';
        with C do
            R := CallerOnly() + '/' + LocalOnly + '/' + NoCol + Format(StrLen(GlobalName()));
        Assert.AreEqual('calleronly/localonly/7', R, 'N07');
    end;

    [Test]
    procedure N08_RepLocalVarBare()
    var
        S: Report "WOBReport";
        LocalName: Text;
        R: Text;
    begin
        LocalName := 'local';
        with S do
            R := LocalName + '/' + ProcName;
        Assert.AreEqual('subject/subject', R, 'N08');
    end;

    [Test]
    procedure N09_PageLocalVarBare()
    var
        S: Page "WOBPage";
        LocalName: Text;
        R: Text;
    begin
        LocalName := 'local';
        with S do
            R := LocalName + '/' + ProcName;
        Assert.AreEqual('subject/subject', R, 'N09');
    end;

    [Test]
    procedure N10_PageBuiltinCaptionVsLocal()
    var
        S: Page "WOBPage";
        Caption: Text;
        R: Text;
    begin
        Caption := 'local';
        with S do
            R := Caption;
        Assert.AreEqual('PageCap', R, 'N10');
    end;

    [Test]
    procedure N11_PageBuiltinCaptionAssign()
    var
        S: Page "WOBPage";
        Caption: Text;
    begin
        Caption := 'local';
        with S do
            Caption := 'assigned';
        Assert.AreEqual('local/assigned', Caption + '/' + S.Caption, 'N11');
    end;

    [Test]
    procedure N12_XmlPortCallerProcedure()
    var
        S: XmlPort "WOBPort";
        R: Text;
    begin
        with S do
            R := ProcName;
        Assert.AreEqual('subject', R, 'N12');
    end;

    [Test]
    procedure N13_QueryColumnVsGlobal()
    var
        Row: Record "WOBRow";
        S: Query "WOBQuery";
        R: Text;
    begin
        Row.DeleteAll();
        Row."No." := 'COL';
        Row.Insert();
        NoCol := 'global';
        with S do begin
            Open();
            if Read() then
                R := NoCol;
            Close();
        end;
        Assert.AreEqual('COL', R, 'N13');
    end;

    [Test]
    procedure N14_QueryColumnVsLocal()
    var
        Row: Record "WOBRow";
        S: Query "WOBQuery";
        NoCol: Text;
        R: Text;
    begin
        Row.DeleteAll();
        Row."No." := 'COL';
        Row.Insert();
        NoCol := 'local';
        with S do begin
            Open();
            if Read() then
                R := NoCol;
            Close();
        end;
        Assert.AreEqual('COL', R, 'N14');
    end;

    [Test]
    procedure N15_TestPageControlVsLocal()
    var
        Row: Record "WOBRow";
        S: TestPage "WOBPage";
        NameCtl: Text;
        R: Text;
    begin
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Name := 'ctlvalue';
        Row.Insert();
        NameCtl := 'local';
        with S do begin
            OpenView();
            R := NameCtl.Value + '/' + Caption;
            Close();
        end;
        Assert.AreEqual('ctlvalue/PageCap - A', R, 'N15');
    end;

    [Test]
    procedure N16_NestedCuCuSameMember()
    var
        A: Codeunit "WOBSub";
        B: Codeunit "WOBSub2";
        R: Text;
    begin
        with A do
            with B do begin
                SetNum(2);
                R := Format(GetNum()) + '/' + OnlySub() + '/' + Only2() + '/' + ProcName() + '/' + CallerOnly();
            end;
        Assert.AreEqual('1002/onlysub0/only2/subject/calleronly/a=0/b=1002', R + '/a=' + Format(A.GetNum()) + '/b=' + Format(B.GetNum()), 'N16');
    end;

    [Test]
    procedure N17_NestedCuOuterRecInner()
    var
        C: Codeunit "WOBSub";
        Row: Record "WOBRow";
        R: Text;
    begin
        C.SetNum(3);
        with C do
            with Row do begin
                Name := 'n';
                R := Format(GetNum()) + '/' + Name + '/' + OnlySub();
            end;
        Assert.AreEqual('700/n/onlysub3', R, 'N17');
    end;

    [Test]
    procedure N18_NestedRecOuterCuInner()
    var
        C: Codeunit "WOBSub";
        Row: Record "WOBRow";
        R: Text;
    begin
        C.SetNum(3);
        with Row do
            with C do
                R := Format(GetNum()) + '/' + OnlySub() + '/' + Format(StrLen("No."));
        Assert.AreEqual('3/onlysub3/0', R, 'N18');
    end;

    [Test]
    procedure N19_IfaceCallAndCaller()
    var
        A: Codeunit "WOBImplA";
        I: Interface "WOBIFace";
        R: Text;
    begin
        I := A;
        with I do begin
            SetNum(4);
            R := Format(GetNum()) + '/' + CallerOnly() + '/' + ProcName();
        end;
        Assert.AreEqual('4/calleronly/caller/a=4', R + '/a=' + Format(A.GetNum()), 'N19');
    end;
}
