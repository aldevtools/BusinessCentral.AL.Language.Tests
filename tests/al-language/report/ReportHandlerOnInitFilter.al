// A filter or a mark that a report's own code set on a data item before a [ReportHandler] took the run.
// The objects are in ReportHandlerOtherSavesView.al.
codeunit 95488 "RHX OnInit Filter Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RHX Log";

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_Su()
    begin
        RunSteps('S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_PuSu()
    begin
        RunSteps('PS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_PuxSu()
    begin
        RunSteps('P.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_CuPuSu()
    begin
        RunSteps('CPS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_CuPuxSu()
    begin
        RunSteps('CP.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_2()
    begin
        RunSteps('2', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_x2()
    begin
        RunSteps('.2', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_4()
    begin
        RunSteps('4', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_x4()
    begin
        RunSteps('.4', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_VuSu()
    begin
        RunSteps('VS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_VuxSu()
    begin
        RunSteps('V.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_Au()
    begin
        RunSteps('A', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_xAu()
    begin
        RunSteps('.A', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_Xu()
    begin
        RunSteps('X', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Id_xXu()
    begin
        RunSteps('.X', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_Su()
    begin
        RunSteps('S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_PuSu()
    begin
        RunSteps('PS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_PuxSu()
    begin
        RunSteps('P.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_CuPuSu()
    begin
        RunSteps('CPS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_CuPuxSu()
    begin
        RunSteps('CP.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_2()
    begin
        RunSteps('2', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_x2()
    begin
        RunSteps('.2', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_4()
    begin
        RunSteps('4', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_x4()
    begin
        RunSteps('.4', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_VuSu()
    begin
        RunSteps('VS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_VuxSu()
    begin
        RunSteps('V.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_Au()
    begin
        RunSteps('A', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_xAu()
    begin
        RunSteps('.A', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_Xu()
    begin
        RunSteps('X', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Id_xXu()
    begin
        RunSteps('.X', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Qty_Su()
    begin
        RunSteps('S', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Qty_xSu()
    begin
        RunSteps('.S', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Qty_CuSu()
    begin
        RunSteps('CS', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Qty_CuxSu()
    begin
        RunSteps('C.S', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Log_Su()
    begin
        RunSteps('S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Log_xSu()
    begin
        RunSteps('.S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Log_CuSu()
    begin
        RunSteps('CS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Marked_Log_CuxSu()
    begin
        RunSteps('C.S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Qty_Su()
    begin
        RunSteps('S', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Qty_xSu()
    begin
        RunSteps('.S', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Qty_CuSu()
    begin
        RunSteps('CS', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Qty_CuxSu()
    begin
        RunSteps('C.S', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Log_Su()
    begin
        RunSteps('S', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Log_xSu()
    begin
        RunSteps('.S', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Log_CuSu()
    begin
        RunSteps('CS', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Marked_Log_CuxSu()
    begin
        RunSteps('C.S', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Plain_Id_Su()
    begin
        RunSteps('S', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Plain_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Plain_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Window_Plain_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Plain_Id_Su()
    begin
        RunSteps('S', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Plain_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Plain_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure NoWindow_Plain_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_Su()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_PuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Log.Add('proc ' + Rep.ViewNow());
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_CuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Clear(Rep);
            Log.Add('clear');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_SuCuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Clear(Rep);
            Log.Add('clear');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_4()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
            Log.Add('saved4');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_2()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Mine.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved2');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_VuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SetTableView(Row);
            Log.Add('view');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_Au()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
            Log.Add('savedP');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_Xu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.Execute('');
            Log.Add('exec');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_FuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Qty_Su()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Qty');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Qty_4()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Qty');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
            Log.Add('saved4');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Qty_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Qty');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Log_Su()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', '');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Log_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', '');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure StepsHandler(var Rep: Report "RHX Page")
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Target: Record "RHX Target" temporary;
        Trig: Record "RHX Trigger";
        Mine: Report "RHX Page";
        SameRep: Report "RHX Same";
        DiffRep: Report "RHX Diff";
        Pub: Codeunit "RHX Pub";
        OutStr: OutStream;
        Plan: Text;
        Step: Text[1];
        I: Integer;
    begin
        if Log.NextCall() > 1 then begin
            Log.Add('H2');
            InnerSteps(Rep);
            exit;
        end;
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Item.SetRange(Id, 12);
        Target.Data.CreateOutStream(OutStr);
        I := 1;
        while I <= StrLen(Plan) do begin
            Step := CopyStr(Plan, I, 1);
            if Step = '.' then begin
                I += 1;
                Act(Rep, CopyStr(Plan, I, 1));
            end else
                case Step of
                'S':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'C':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'V':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'P':
                    begin
                        Log.Add('proc ' + Rep.ViewNow());
                    end;
                '2':
                    begin
                        Mine.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved2');
                    end;
                '4':
                    begin
                        Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                        Log.Add('saved4');
                    end;
                'A':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('savedP');
                    end;
                'X':
                    begin
                        Rep.Execute('');
                        Log.Add('exec');
                    end;
        end;
            I += 1;
        end;
    end;

    local procedure Act(var Rep: Report "RHX Page"; Step: Text[1])
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Target: Record "RHX Target" temporary;
        Trig: Record "RHX Trigger";
        Mine: Report "RHX Page";
        SameRep: Report "RHX Same";
        DiffRep: Report "RHX Diff";
        Pub: Codeunit "RHX Pub";
        OutStr: OutStream;
    begin
        Row.SetRange(Id, 1);
        Item.SetRange(Id, 12);
        Target.Data.CreateOutStream(OutStr);
        case Step of
                'S':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'C':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'V':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'P':
                    begin
                        Log.Add('proc ' + Rep.ViewNow());
                    end;
                '2':
                    begin
                        Mine.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved2');
                    end;
                '4':
                    begin
                        Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                        Log.Add('saved4');
                    end;
                'A':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('savedP');
                    end;
                'X':
                    begin
                        Rep.Execute('');
                        Log.Add('exec');
                    end;
        end;
    end;

    local procedure InnerSteps(var Rep: Report "RHX Page")
    var
        Target: Record "RHX Target" temporary;
        Mine: Report "RHX Page";
        OutStr: OutStream;
    begin
        Target.Data.CreateOutStream(OutStr);
        case Log.GetInner() of
            'S':
                begin
                    Rep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in');
                end;
            'O':
                begin
                    Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in4');
                end;
            'P':
                begin
                    Mine.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in2');
                end;
        end;
    end;

    local procedure Start()
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Trig: Record "RHX Trigger";
        I: Integer;
        Discard: Text;
    begin
        Row.DeleteAll();
        Item.DeleteAll();
        Trig.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Qty := 40 - 10 * I;
            Row.Insert();
            Item.Id := 10 + I;
            Item.Insert();
        end;
        Commit();
        Discard := Log.Take();
    end;

    local procedure RunSteps(Plan: Text; Inner: Text; InitDoes: Text; ReqWindow: Boolean; Marked: Boolean)
    var
        Row: Record "RHX Row";
    begin
        Start();
        Log.Set(Plan, Inner, InitDoes);
        asserterror
        begin
            if Marked then begin
                Row.Get(2);
                Row.Mark(true);
                Row.Get(3);
                Row.Mark(true);
                Row.MarkedOnly(true);
                Report.Run(Report::"RHX Page", ReqWindow, false, Row);
            end else
                Report.Run(Report::"RHX Page", ReqWindow);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
    end;
}

