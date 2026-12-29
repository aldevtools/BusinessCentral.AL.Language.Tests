// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-statements
// Scope: in-scope
// Fixtures used: WithOnObjectsFixtures.al, test codeunit 86032, Library Assert
// Probe: measured on a BC 28.5 service tier with a standalone app; every expected value is what that tier produced.
// Facts: "with X do" on a non-record subject (and the record cells that show the same rule): members called and built-ins
// used through it, how often a function-result or array-element subject is evaluated (again at every member reference),
// assigning and clearing the subject inside the block, parameters, exit, break and Error.
// Not measured: "with" on a query, xmlport or report function result; report RunModal with a request page; page Run;
// FieldRef, stream and Dialog subjects at run time; other BC versions.
codeunit 86032 "WA Flow"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "WA Log";
        Idx: Integer;

    [Test]
    procedure F01_CuCallAndRun()
    var
        C: Codeunit "WA Sub";
        B: Boolean;
    begin
        with C do begin
            SetNum(5);
            B := Run();
            Run();
        end;
        Assert.AreEqual('Yes/205', Format(B) + '/' + Format(C.GetNum()), 'F01');
    end;

    [Test]
    procedure F02_RepSetAndRunModal()
    var
        S: Report "WA Report";
    begin
        Log.Reset();
        with S do begin
            SetNum(7);
            UseRequestPage(false);
            RunModal();
        end;
        Assert.AreEqual('ran7;/7', Log.Get() + '/' + Format(S.GetNum()), 'F02');
    end;

    [Test]
    procedure F03_PageBuiltins()
    var
        Row: Record "WA Row";
        S: Page "WA Page";
        R: Text;
    begin
        with S do begin
            SetNum(8);
            LookupMode(true);
            Editable(false);
            Caption := 'NewCap';
            SetTableView(Row);
            R := Format(LookupMode) + '/' + Format(Editable) + '/' + Caption;
        end;
        Assert.AreEqual('Yes/No/NewCap/NewCap/Yes/8', R + '/' + S.Caption + '/' + Format(S.LookupMode) + '/' + Format(S.GetNum()), 'F03');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure F04_PageRunModal()
    var
        S: Page "WA Page";
        A: Action;
    begin
        Log.Reset();
        asserterror
            with S do begin
                LookupMode(true);
                A := RunModal();
            end;
        Assert.ExpectedError('The built-in action = OK is not found on the page.');
    end;

    [ModalPageHandler]
    procedure PageHandler(var P: TestPage "WA Page")
    begin
        Log.Add('handler:' + P.Caption);
        P.OK().Invoke();
    end;

    [Test]
    procedure F05_XmlPortSetAndExport()
    var
        Row: Record "WA Row";
        S: XmlPort "WA Port";
        R: Integer;
    begin
        with S do begin
            SetNum(9);
            SetTableView(Row);
            R := GetNum();
        end;
        Assert.AreEqual('9/9', Format(R) + '/' + Format(S.GetNum()), 'F05');
    end;

    [Test]
    procedure F06_QueryBuiltins()
    var
        Row: Record "WA Row";
        S: Query "WA Query";
        R: Text;
    begin
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Name := 'x';
        Row.Insert();
        Row."No." := 'B';
        Row.Name := 'y';
        Row.Insert();
        with S do begin
            SetRange(NameFilter, 'y');
            Open();
            while Read() do
                R += NoCol + ',';
            Close();
        end;
        Assert.AreEqual('B,', R, 'F06');
    end;

    [Test]
    procedure F07_TestPageSet()
    var
        Row: Record "WA Row";
        S: TestPage "WA Page";
    begin
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Insert();
        with S do begin
            OpenEdit();
            NameCtl.SetValue('typed');
            Close();
        end;
        Row.Get('A');
        Assert.AreEqual('typed', Row.Name, 'F07');
    end;

    [Test]
    procedure F08_EvalCountCodeunitResult()
    var
        R: Integer;
    begin
        Log.Reset();
        with MakeSub() do begin
            SetNum(1);
            SetNum(GetNum() + 1);
            R := GetNum();
        end;
        Assert.AreEqual('0/make1;make2;make3;make4;', Format(R) + '/' + Log.Get(), 'F08');
    end;

    local procedure MakeSub(): Codeunit "WA Sub"
    var
        C: Codeunit "WA Sub";
    begin
        Log.Add('make' + Format(Log.Next()));
        exit(C);
    end;

    [Test]
    procedure F09_EvalCountRecordResult()
    var
        R: Text;
    begin
        Log.Reset();
        with MakeRow() do begin
            Name := 'changed';
            R := "No." + '/' + Name;
        end;
        Assert.AreEqual('M2/made/make;make;make;', R + '/' + Log.Get(), 'F09');
    end;

    local procedure MakeRow(): Record "WA Row"
    var
        Row: Record "WA Row";
    begin
        Row."No." := 'M' + Format(Log.Next());
        Row.Name := 'made';
        Log.Add('make');
        exit(Row);
    end;

    [Test]
    procedure F10_EvalEmptyBlock()
    begin
        Log.Reset();
        with MakeSub() do begin
        end;
        Assert.AreEqual('', Log.Get(), 'F10');
    end;

    [Test]
    procedure F11_ArrayIndexFunctionOnce()
    var
        C: array[2] of Codeunit "WA Sub";
    begin
        Log.Reset();
        asserterror
            with C[NextIdx()] do begin
                SetNum(1);
                SetNum(GetNum() + 1);
            end;
        Assert.ExpectedError('Index out of bounds.');
    end;

    local procedure NextIdx(): Integer
    var
        N: Integer;
    begin
        N := Log.Next();
        Log.Add('idx' + Format(N));
        exit(N);
    end;

    [Test]
    procedure F12_ArrayIndexChangedInsideCu()
    var
        C: array[2] of Codeunit "WA Sub";
    begin
        Idx := 1;
        with C[Idx] do begin
            SetNum(1);
            Idx := 2;
            SetNum(2);
        end;
        Assert.AreEqual('1/2', Format(C[1].GetNum()) + '/' + Format(C[2].GetNum()), 'F12');
    end;

    [Test]
    procedure F13_ArrayIndexChangedInsideRec()
    var
        Row: array[2] of Record "WA Row";
    begin
        Idx := 1;
        with Row[Idx] do begin
            Name := 'first';
            Idx := 2;
            Name := 'second';
        end;
        Assert.AreEqual('first/second', Row[1].Name + '/' + Row[2].Name, 'F13');
    end;

    [Test]
    procedure F14_AssignSubjectCu()
    var
        C: Codeunit "WA Sub";
        D: Codeunit "WA Sub";
        Keep: Codeunit "WA Sub";
        R: Integer;
    begin
        C.SetNum(1);
        D.SetNum(20);
        Keep := C;
        with C do begin
            C := D;
            R := GetNum();
            SetNum(30);
        end;
        Assert.AreEqual('20/old=1/C=30/D=30', Format(R) + '/old=' + Format(Keep.GetNum()) + '/C=' + Format(C.GetNum()) + '/D=' + Format(D.GetNum()), 'F14');
    end;

    [Test]
    procedure F15_ClearSubjectCu()
    var
        C: Codeunit "WA Sub";
        R: Integer;
    begin
        C.SetNum(1);
        with C do begin
            Clear(C);
            R := GetNum();
            SetNum(30);
        end;
        Assert.AreEqual('0/C=30', Format(R) + '/C=' + Format(C.GetNum()), 'F15');
    end;

    [Test]
    procedure F16_AssignSubjectRec()
    var
        A: Record "WA Row";
        B: Record "WA Row";
        R: Text;
    begin
        A.Name := 'a';
        B.Name := 'b';
        with A do begin
            A := B;
            R := Name;
            Name := 'w';
        end;
        Assert.AreEqual('b/A=w/B=b', R + '/A=' + A.Name + '/B=' + B.Name, 'F16');
    end;

    [Test]
    procedure F17_AssignSubjectIface()
    var
        A: Codeunit "WA ImplA";
        B: Codeunit "WA ImplB";
        I: Interface "WA IFace";
        R: Integer;
    begin
        I := A;
        with I do begin
            SetNum(1);
            I := B;
            SetNum(2);
            R := GetNum();
        end;
        Assert.AreEqual('5002/a=1/b=5002', Format(R) + '/a=' + Format(A.GetNum()) + '/b=' + Format(B.GetNum()), 'F17');
    end;

    [Test]
    procedure F18_ClearSubjectReport()
    var
        S: Report "WA Report";
        R: Integer;
    begin
        S.SetNum(1);
        with S do begin
            Clear(S);
            R := GetNum();
            SetNum(30);
        end;
        Assert.AreEqual('0/S=30', Format(R) + '/S=' + Format(S.GetNum()), 'F18');
    end;

    local procedure ByValCu(C: Codeunit "WA Sub")
    begin
        with C do
            SetNum(GetNum() + 1);
    end;

    local procedure ByVarCu(var C: Codeunit "WA Sub")
    begin
        with C do
            SetNum(GetNum() + 1);
    end;

    local procedure ByValRep(S: Report "WA Report")
    begin
        with S do
            SetNum(GetNum() + 1);
    end;

    local procedure ByVarRep(var S: Report "WA Report")
    begin
        with S do
            SetNum(GetNum() + 1);
    end;

    local procedure ByValPage(S: Page "WA Page")
    begin
        with S do
            SetNum(GetNum() + 1);
    end;

    local procedure ByValRec(S: Record "WA Row")
    begin
        with S do
            Name := Name + '!';
    end;

    local procedure ByVarRec(var S: Record "WA Row")
    begin
        with S do
            Name := Name + '!';
    end;

    [Test]
    procedure F19_Parameters()
    var
        C: Codeunit "WA Sub";
        S: Report "WA Report";
        P: Page "WA Page";
        Row: Record "WA Row";
        R: Text;
    begin
        C.SetNum(1);
        ByValCu(C);
        R := 'cuVal=' + Format(C.GetNum());
        ByVarCu(C);
        R += ',cuVar=' + Format(C.GetNum());
        S.SetNum(1);
        ByValRep(S);
        R += ',repVal=' + Format(S.GetNum());
        ByVarRep(S);
        R += ',repVar=' + Format(S.GetNum());
        P.SetNum(1);
        ByValPage(P);
        R += ',pageVal=' + Format(P.GetNum());
        Row.Name := 'r';
        ByValRec(Row);
        R += ',recVal=' + Row.Name;
        ByVarRec(Row);
        R += ',recVar=' + Row.Name;
        Assert.AreEqual('cuVal=2,cuVar=3,repVal=2,repVar=3,pageVal=2,recVal=r,recVar=r!', R, 'F19');
    end;

    local procedure ExitInWith(var C: Codeunit "WA Sub"): Integer
    begin
        with C do begin
            SetNum(11);
            if true then
                exit(GetNum());
            SetNum(12);
        end;
        exit(0);
    end;

    [Test]
    procedure F20_Exit()
    var
        C: Codeunit "WA Sub";
        R: Integer;
    begin
        R := ExitInWith(C);
        Assert.AreEqual('11/11', Format(R) + '/' + Format(C.GetNum()), 'F20');
    end;

    [Test]
    procedure F21_Break()
    var
        C: Codeunit "WA Sub";
        i: Integer;
    begin
        for i := 1 to 3 do
            with C do begin
                SetNum(i);
                if i = 2 then
                    break;
            end;
        Assert.AreEqual('2/2', Format(i) + '/' + Format(C.GetNum()), 'F21');
    end;

    [Test]
    procedure F22_Error()
    var
        C: Codeunit "WA Sub";
        S: Report "WA Report";
        R: Text;
    begin
        asserterror
            with C do begin
                SetNum(13);
                Error('boom %1', GetNum());
            end;
        R := GetLastErrorText() + '/' + Format(C.GetNum());
        asserterror
            with S do begin
                SetNum(14);
                Error('boom %1', GetNum());
            end;
        Assert.AreEqual('boom 13/13/boom 14/14', R + '/' + GetLastErrorText() + '/' + Format(S.GetNum()), 'F22');
    end;

    [Test]
    procedure F23_IfaceFunctionResult()
    var
        R: Integer;
    begin
        Log.Reset();
        with MakeIface() do begin
            SetNum(1);
            R := GetNum();
        end;
        Assert.AreEqual('0/make1;make2;', Format(R) + '/' + Log.Get(), 'F23');
    end;

    local procedure MakeIface(): Interface "WA IFace"
    var
        A: Codeunit "WA ImplA";
    begin
        Log.Add('make' + Format(Log.Next()));
        exit(A);
    end;

    [Test]
    procedure F24_OtherTypes()
    var
        L: List of [Integer];
        D: Dictionary of [Integer, Integer];
        J: JsonObject;
        T: TextBuilder;
        E: XmlElement;
        Ref: RecordRef;
        R: Text;
    begin
        with L do begin
            Add(1);
            Add(2);
            R := Format(Count);
        end;
        with D do begin
            Add(1, 2);
            R += '/' + Format(Count);
        end;
        with J do begin
            Add('a', 1);
            R += '/' + Format(Contains('a'));
        end;
        with T do begin
            Append('ab');
            R += '/' + ToText() + Format(Length);
        end;
        E := XmlElement.Create('e');
        with E do begin
            SetAttribute('a', 'b');
            R += '/' + Name;
        end;
        with Ref do begin
            Open(Database::"WA Row");
            R += '/' + Format(Number, 0, 9);
            Close();
        end;
        Assert.AreEqual('2/1/Yes/ab2/e/86000/2/2', R + '/' + Format(L.Count) + '/' + Format(T.Length), 'F24');
    end;
}
