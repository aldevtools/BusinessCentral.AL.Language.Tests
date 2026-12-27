// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/triggers-auto/pagefield/devenv-onvalidate-pagefield-trigger
// Scope: which TestPage SetValue runs the OnValidate chain a second time, when a trigger writes the value the control
// held before SetValue.
// Fixtures used: see OvrFixtures.al, OvrPages.al, OvrExtensions.al.
// Probe: written against BC 28.5 and 29.0 (same result), standalone app, 881 cells; these are a selection.
// What BC does:
// - A page repeats when it is a request page, a List, a ListPart, a Worksheet, or any page opened with Page.Run.
// - A Card, StandardDialog, Document, NavigatePage, ListPlus or CardPart opened on the TestPage does not.
// - On a repeating page the chain runs again when the value after run 1 equals the value the control held before
//   SetValue and differs from the value entered. The second run sees the written value. There is no third run.
// - An Error in the second run is a normal validation error.
codeunit 60805 "OVR Second Run Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";
        Ctl: Codeunit "OVR Ctl";

    local procedure Setup(Mode: Text; Writer: Text; Preset: Integer; Insert: Boolean)
    var
        Row: Record "OVR Row";
    begin
        ClearLastError();
        Ctl.Reset(Mode, Writer, Preset);
        Row.DeleteAll();
        if Insert then begin
            Row.ID := 1;
            if Preset > 0 then begin
                Row.FBool := Ctl.VBool(Preset);
                Row.FInt := Ctl.VInt(Preset);
                Row.FDec := Ctl.VDec(Preset);
                Row.FCode := Ctl.VCode(Preset);
                Row.FText := Ctl.VText(Preset);
                Row.FOpt := Ctl.VOpt(Preset);
                Row.FEnum := Ctl.VEnum(Preset);
                Row.FDate := Ctl.VDate(Preset);
            end;
            Row.Insert();
        end;
        Commit();
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Ctl.Get(), 'The triggers that ran and the values they saw');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesBlank_Twice')]
    procedure RequestPage_VarInt_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_FieldInt_WritesBlank_Twice')]
    procedure RequestPage_FieldInt_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_FieldInt_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.FInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_ReqNoSource_VarInt_WritesBlank_Twice')]
    procedure ReqNoSource_VarInt_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR RepNS", true);
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [RequestPageHandler]
    procedure RH_ReqNoSource_VarInt_WritesBlank_Twice(var RP: TestRequestPage "OVR RepNS")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_VarInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [Test]
    procedure List_FieldInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure TempList_VarInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR List Temp";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, false);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [Test]
    procedure TempList_FieldInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR List Temp";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, false);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;');
    end;

    [Test]
    procedure ListPart_VarInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR Host";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.P.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.P.VInt.Value());
        TP.Close();
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [Test]
    procedure ListPart_FieldInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR Host";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.P.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.P.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure Worksheet_VarInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR Work";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [Test]
    procedure Worksheet_FieldInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR Work";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure Card_VarInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure Card_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure TempCard_VarInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Temp Card";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, false);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure TempCard_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Temp Card";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, false);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;');
    end;

    [Test]
    procedure StdDialog_VarInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Std Dialog";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure StdDialog_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Std Dialog";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure Document_VarInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Doc";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure Document_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Doc";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure NavigatePage_VarInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Nav";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure NavigatePage_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Nav";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure ListPlus_VarInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Plus";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure ListPlus_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR Plus";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure CardPart_VarInt_WritesBlank_Once()
    var
        TP: TestPage "OVR HostC";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.P.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.P.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure CardPart_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR HostC";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.P.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.P.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesValue2_Once')]
    procedure RequestPage_VarInt_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;ret;val=7;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_ReqNoSource_VarInt_WritesValue2_Once')]
    procedure ReqNoSource_VarInt_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR RepNS", true);
        Check('c:Int=5;ret;val=7;');
    end;

    [RequestPageHandler]
    procedure RH_ReqNoSource_VarInt_WritesValue2_Once(var RP: TestRequestPage "OVR RepNS")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldInt_WritesValue2_Once()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;modify;db=7;');
    end;

    [Test]
    procedure ListPart_VarInt_WritesValue2_Once()
    var
        TP: TestPage "OVR Host";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, true);
        TP.OpenEdit();
        TP.P.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.P.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=7;');
    end;

    [Test]
    procedure Worksheet_FieldInt_WritesValue2_Once()
    var
        TP: TestPage "OVR Work";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;modify;db=7;');
    end;

    [Test]
    procedure TempList_FieldInt_WritesValue2_Once()
    var
        TP: TestPage "OVR List Temp";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, false);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;modify;');
    end;

    [Test]
    procedure Card_FieldInt_WritesValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;modify;db=7;');
    end;

    [Test]
    [HandlerFunctions('PH_Card_VarInt_WritesBlank_PageRun_Twice')]
    procedure Card_VarInt_WritesBlank_PageRun_Twice()
    begin
        Setup('init', 'c', 0, true);
        Page.Run(Page::"OVR Card");
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [PageHandler]
    procedure PH_Card_VarInt_WritesBlank_PageRun_Twice(var TP: TestPage "OVR Card")
    begin
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_Card_VarInt_WritesValue2_PageRun_Once')]
    procedure Card_VarInt_WritesValue2_PageRun_Once()
    begin
        Setup('other', 'c', 0, true);
        Page.Run(Page::"OVR Card");
        Check('c:Int=5;ret;val=7;');
    end;

    [PageHandler]
    procedure PH_Card_VarInt_WritesValue2_PageRun_Once(var TP: TestPage "OVR Card")
    begin
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_TempCard_FieldInt_WritesBlank_PageRun_Twice')]
    procedure TempCard_FieldInt_WritesBlank_PageRun_Twice()
    begin
        Setup('init', 'c', 0, false);
        Page.Run(Page::"OVR Temp Card");
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;');
    end;

    [PageHandler]
    procedure PH_TempCard_FieldInt_WritesBlank_PageRun_Twice(var TP: TestPage "OVR Temp Card")
    begin
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_TempCard_FieldInt_WritesValue2_PageRun_Once')]
    procedure TempCard_FieldInt_WritesValue2_PageRun_Once()
    begin
        Setup('other', 'c', 0, false);
        Page.Run(Page::"OVR Temp Card");
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;modify;');
    end;

    [PageHandler]
    procedure PH_TempCard_FieldInt_WritesValue2_PageRun_Once(var TP: TestPage "OVR Temp Card")
    begin
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_List_FieldInt_WritesBlank_PageRun_Twice')]
    procedure List_FieldInt_WritesBlank_PageRun_Twice()
    begin
        Setup('init', 'c', 0, true);
        Page.Run(Page::"OVR List");
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;');
    end;

    [PageHandler]
    procedure PH_List_FieldInt_WritesBlank_PageRun_Twice(var TP: TestPage "OVR List")
    begin
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_List_FieldInt_WritesValue2_PageRun_Once')]
    procedure List_FieldInt_WritesValue2_PageRun_Once()
    begin
        Setup('other', 'c', 0, true);
        Page.Run(Page::"OVR List");
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;modify;');
    end;

    [PageHandler]
    procedure PH_List_FieldInt_WritesValue2_PageRun_Once(var TP: TestPage "OVR List")
    begin
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_StdDialog_VarInt_WritesBlank_PageRun_Twice')]
    procedure StdDialog_VarInt_WritesBlank_PageRun_Twice()
    begin
        Setup('init', 'c', 0, true);
        Page.Run(Page::"OVR Std Dialog");
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [PageHandler]
    procedure PH_StdDialog_VarInt_WritesBlank_PageRun_Twice(var TP: TestPage "OVR Std Dialog")
    begin
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_StdDialog_VarInt_WritesValue2_PageRun_Once')]
    procedure StdDialog_VarInt_WritesValue2_PageRun_Once()
    begin
        Setup('other', 'c', 0, true);
        Page.Run(Page::"OVR Std Dialog");
        Check('c:Int=5;ret;val=7;');
    end;

    [PageHandler]
    procedure PH_StdDialog_VarInt_WritesValue2_PageRun_Once(var TP: TestPage "OVR Std Dialog")
    begin
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_Document_FieldInt_WritesBlank_PageRun_Twice')]
    procedure Document_FieldInt_WritesBlank_PageRun_Twice()
    begin
        Setup('init', 'c', 0, true);
        Page.Run(Page::"OVR Doc");
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;');
    end;

    [PageHandler]
    procedure PH_Document_FieldInt_WritesBlank_PageRun_Twice(var TP: TestPage "OVR Doc")
    begin
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_Document_FieldInt_WritesValue2_PageRun_Once')]
    procedure Document_FieldInt_WritesValue2_PageRun_Once()
    begin
        Setup('other', 'c', 0, true);
        Page.Run(Page::"OVR Doc");
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;modify;');
    end;

    [PageHandler]
    procedure PH_Document_FieldInt_WritesValue2_PageRun_Once(var TP: TestPage "OVR Doc")
    begin
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_Worksheet_VarInt_WritesBlank_PageRun_Twice')]
    procedure Worksheet_VarInt_WritesBlank_PageRun_Twice()
    begin
        Setup('init', 'c', 0, true);
        Page.Run(Page::"OVR Work");
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [PageHandler]
    procedure PH_Worksheet_VarInt_WritesBlank_PageRun_Twice(var TP: TestPage "OVR Work")
    begin
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_Worksheet_VarInt_WritesValue2_PageRun_Once')]
    procedure Worksheet_VarInt_WritesValue2_PageRun_Once()
    begin
        Setup('other', 'c', 0, true);
        Page.Run(Page::"OVR Work");
        Check('c:Int=5;ret;val=7;');
    end;

    [PageHandler]
    procedure PH_Worksheet_VarInt_WritesValue2_PageRun_Once(var TP: TestPage "OVR Work")
    begin
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
    end;

    [Test]
    [HandlerFunctions('PH_Card_FieldInt_WritesValue2_PageRunOverValue2_Twice')]
    procedure Card_FieldInt_WritesValue2_PageRunOverValue2_Twice()
    begin
        Setup('other', 'c', 2, true);
        Page.Run(Page::"OVR Card");
        Check('t:Int=5(x7);c:Int=5(x7);t:Int=7(x7);c:Int=7(x7);ret;val=7;modify;');
    end;

    [PageHandler]
    procedure PH_Card_FieldInt_WritesValue2_PageRunOverValue2_Twice(var TP: TestPage "OVR Card")
    begin
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
    end;

    [Test]
    procedure Card_VarInt_WritesBlank_OpenNew_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenNew();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=0;');
    end;

    [Test]
    procedure List_VarInt_WritesBlank_OpenNew_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenNew();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [Test]
    procedure List_VarInt_WritesValue2_OpenNew_Once()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, true);
        TP.OpenNew();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('c:Int=5;ret;val=7;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarBool_WritesBlank_Twice')]
    procedure RequestPage_VarBool_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Bool=true;c:Bool=false;ret;val=No;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarBool_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VBool.SetValue(true);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VBool.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarBool_WritesValue2_Twice')]
    procedure RequestPage_VarBool_WritesValue2_Twice()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Bool=true;c:Bool=false;ret;val=No;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarBool_WritesValue2_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VBool.SetValue(true);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VBool.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldInt_WritesValue2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x7);c:Int=5(x7);t:Int=7(x7);c:Int=7(x7);ret;val=7;modify;db=7;');
    end;

    [Test]
    procedure Card_FieldInt_WritesValue2_OverValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x7);c:Int=5(x7);ret;val=7;modify;db=7;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarDec_WritesBlank_Twice')]
    procedure RequestPage_VarDec_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Dec=1.5;c:Dec=0;ret;val=0.00;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarDec_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VDec.SetValue(1.5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VDec.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarDec_WritesValue2_Once')]
    procedure RequestPage_VarDec_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Dec=1.5;ret;val=2.25;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarDec_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VDec.SetValue(1.5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VDec.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldDec_WritesValue2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FDec.SetValue(1.5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FDec.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FDec, 0, 9));
        Check('t:Dec=1.5(x2.25);c:Dec=1.5(x2.25);t:Dec=2.25(x2.25);c:Dec=2.25(x2.25);ret;val=2.25;modify;db=2.25;');
    end;

    [Test]
    procedure Card_FieldDec_WritesValue2_OverValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FDec.SetValue(1.5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FDec.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FDec, 0, 9));
        Check('t:Dec=1.5(x2.25);c:Dec=1.5(x2.25);ret;val=2.25;modify;db=2.25;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarCode_WritesBlank_Twice')]
    procedure RequestPage_VarCode_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Code=ABC;c:Code=;ret;val=;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarCode_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VCode.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VCode.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarCode_WritesValue2_Once')]
    procedure RequestPage_VarCode_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Code=ABC;ret;val=XYZ;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarCode_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VCode.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VCode.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldCode_WritesValue2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FCode.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FCode.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FCode, 0, 9));
        Check('t:Code=ABC(xXYZ);c:Code=ABC(xXYZ);t:Code=XYZ(xXYZ);c:Code=XYZ(xXYZ);ret;val=XYZ;modify;db=XYZ;');
    end;

    [Test]
    procedure Card_FieldCode_WritesValue2_OverValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FCode.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FCode.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FCode, 0, 9));
        Check('t:Code=ABC(xXYZ);c:Code=ABC(xXYZ);ret;val=XYZ;modify;db=XYZ;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarText_WritesBlank_Twice')]
    procedure RequestPage_VarText_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Text=abc;c:Text=;ret;val=;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarText_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VText.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VText.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarText_WritesValue2_Once')]
    procedure RequestPage_VarText_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Text=abc;ret;val=xyz;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarText_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VText.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VText.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldText_WritesValue2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FText.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FText.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FText, 0, 9));
        Check('t:Text=abc(xxyz);c:Text=abc(xxyz);t:Text=xyz(xxyz);c:Text=xyz(xxyz);ret;val=xyz;modify;db=xyz;');
    end;

    [Test]
    procedure Card_FieldText_WritesValue2_OverValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FText.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FText.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FText, 0, 9));
        Check('t:Text=abc(xxyz);c:Text=abc(xxyz);ret;val=xyz;modify;db=xyz;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarOption_WritesBlank_Twice')]
    procedure RequestPage_VarOption_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Opt=1;c:Opt=0;ret;val=A;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarOption_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VOpt.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VOpt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarOption_WritesValue2_Once')]
    procedure RequestPage_VarOption_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Opt=1;ret;val=C;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarOption_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VOpt.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VOpt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldOption_WritesValue2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FOpt.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FOpt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FOpt, 0, 9));
        Check('t:Opt=1(x2);c:Opt=1(x2);t:Opt=2(x2);c:Opt=2(x2);ret;val=C;modify;db=2;');
    end;

    [Test]
    procedure Card_FieldOption_WritesValue2_OverValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FOpt.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FOpt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FOpt, 0, 9));
        Check('t:Opt=1(x2);c:Opt=1(x2);ret;val=C;modify;db=2;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarEnum_WritesBlank_Twice')]
    procedure RequestPage_VarEnum_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Enum=1;c:Enum=0;ret;val=A;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarEnum_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VEnum.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VEnum.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarEnum_WritesValue2_Once')]
    procedure RequestPage_VarEnum_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Enum=1;ret;val=C;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarEnum_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VEnum.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VEnum.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldEnum_WritesValue2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FEnum.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FEnum.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FEnum, 0, 9));
        Check('t:Enum=1(x2);c:Enum=1(x2);t:Enum=2(x2);c:Enum=2(x2);ret;val=C;modify;db=2;');
    end;

    [Test]
    procedure Card_FieldEnum_WritesValue2_OverValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FEnum.SetValue('B');
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FEnum.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FEnum, 0, 9));
        Check('t:Enum=1(x2);c:Enum=1(x2);ret;val=C;modify;db=2;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarDate_WritesBlank_Twice')]
    procedure RequestPage_VarDate_WritesBlank_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Date=2026-01-15;c:Date=;ret;val=;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarDate_WritesBlank_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VDate.SetValue(DMY2Date(15, 1, 2026));
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VDate.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarDate_WritesValue2_Once')]
    procedure RequestPage_VarDate_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Date=2026-01-15;ret;val=2/20/2026;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarDate_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VDate.SetValue(DMY2Date(15, 1, 2026));
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VDate.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldDate_WritesValue2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FDate.SetValue(DMY2Date(15, 1, 2026));
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FDate.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FDate, 0, 9));
        Check('t:Date=2026-01-15(x2026-02-20);c:Date=2026-01-15(x2026-02-20);t:Date=2026-02-20(x2026-02-20);c:Date=2026-02-20(x2026-02-20);ret;val=2/20/2026;modify;db=2026-02-20;');
    end;

    [Test]
    procedure Card_FieldDate_WritesValue2_OverValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 2, true);
        TP.OpenEdit();
        TP.FDate.SetValue(DMY2Date(15, 1, 2026));
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FDate.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FDate, 0, 9));
        Check('t:Date=2026-01-15(x2026-02-20);c:Date=2026-01-15(x2026-02-20);ret;val=2/20/2026;modify;db=2026-02-20;');
    end;

    [Test]
    procedure List_FieldBool_WritesEntered_OverTrue_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('set', 'c', 1, true);
        TP.OpenEdit();
        TP.FBool.SetValue(false);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FBool.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FBool, 0, 9));
        Check('t:Bool=false(xtrue);c:Bool=false(xtrue);t:Bool=true(xtrue);c:Bool=true(xtrue);ret;val=Yes;modify;db=true;');
    end;

    [Test]
    procedure Card_FieldBool_WritesEntered_OverTrue_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('set', 'c', 1, true);
        TP.OpenEdit();
        TP.FBool.SetValue(false);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FBool.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FBool, 0, 9));
        Check('t:Bool=false(xtrue);c:Bool=false(xtrue);ret;val=Yes;modify;db=true;');
    end;

    [Test]
    procedure Card_FieldBool_WritesValue2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, true);
        TP.OpenEdit();
        TP.FBool.SetValue(true);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FBool.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FBool, 0, 9));
        Check('t:Bool=true(xfalse);c:Bool=true(xfalse);ret;val=No;modify;db=false;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarCode_WritesCaseVar_Once')]
    procedure RequestPage_VarCode_WritesCaseVar_Once()
    begin
        Setup('case', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Code=ABC;ret;val=ABC;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarCode_WritesCaseVar_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VCode.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VCode.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarCode_WritesCaseVar_Over1_Twice')]
    procedure RequestPage_VarCode_WritesCaseVar_Over1_Twice()
    begin
        Setup('case', 'c', 1, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Code=XYZ;c:Code=ABC;ret;val=ABC;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarCode_WritesCaseVar_Over1_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VCode.SetValue('xyz');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VCode.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarText_WritesCaseVar_Once')]
    procedure RequestPage_VarText_WritesCaseVar_Once()
    begin
        Setup('case', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Text=abc;ret;val=ABC;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarText_WritesCaseVar_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VText.SetValue('abc');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VText.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarText_WritesCaseVar_Over1_Once')]
    procedure RequestPage_VarText_WritesCaseVar_Over1_Once()
    begin
        Setup('case', 'c', 1, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Text=xyz;ret;val=ABC;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarText_WritesCaseVar_Over1_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VText.SetValue('xyz');
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VText.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesEntered_Once')]
    procedure RequestPage_VarInt_WritesEntered_Once()
    begin
        Setup('set', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;ret;val=5;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesEntered_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesEntered_Over1_Twice')]
    procedure RequestPage_VarInt_WritesEntered_Over1_Twice()
    begin
        Setup('set', 'c', 1, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=7;c:Int=5;ret;val=5;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesEntered_Over1_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(7);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_NoWrite_OverValue2_Once')]
    procedure RequestPage_VarInt_NoWrite_OverValue2_Once()
    begin
        Setup('none', 'c', 2, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;ret;val=5;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_NoWrite_OverValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure Card_FieldInt_NoWrite_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('none', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=5;modify;db=5;');
    end;

    [Test]
    procedure ListExt_FieldInt_WritesBlank_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=5(x0);ea:Int=0(x0);sa:Int=0(x0);t:Int=0(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure CardExt_FieldInt_WritesBlank_Once()
    var
        TP: TestPage "OVR CardX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=5(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure ListExt_FieldInt_WritesBlank_ByTable_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('init', 't', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);t:Int=0(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure CardExt_FieldInt_WritesBlank_ByTable_Once()
    var
        TP: TestPage "OVR CardX";
        Row: Record "OVR Row";
    begin
        Setup('init', 't', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure ListExt_FieldInt_WritesBlank_ByExtBefore_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'eb', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);t:Int=0(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure CardExt_FieldInt_WritesBlank_ByExtBefore_Once()
    var
        TP: TestPage "OVR CardX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'eb', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure ListExt_FieldInt_WritesBlank_ByExtAfter_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'ea', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=5(x0);ea:Int=5(x0);sa:Int=0(x0);t:Int=0(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure CardExt_FieldInt_WritesBlank_ByExtAfter_Once()
    var
        TP: TestPage "OVR CardX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'ea', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=5(x0);ea:Int=5(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure ListExt_FieldInt_WritesBlank_BySubBefore_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'sb', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);t:Int=0(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure CardExt_FieldInt_WritesBlank_BySubBefore_Once()
    var
        TP: TestPage "OVR CardX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'sb', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure ListExt_FieldInt_WritesBlank_BySubAfter_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'sa', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=5(x0);ea:Int=5(x0);sa:Int=5(x0);t:Int=0(x0);sb:Int=0(x0);eb:Int=0(x0);c:Int=0(x0);ea:Int=0(x0);sa:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure CardExt_FieldInt_WritesBlank_BySubAfter_Once()
    var
        TP: TestPage "OVR CardX";
        Row: Record "OVR Row";
    begin
        Setup('init', 'sa', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);sb:Int=5(x0);eb:Int=5(x0);c:Int=5(x0);ea:Int=5(x0);sa:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure ListExt_FieldInt_ErrorRun2_ByTable_OverValue2_Once()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('error2', 't', 2, true);
        TP.OpenEdit();
        asserterror
        begin
            TP.FInt.SetValue(5);
            Ctl.Log('ret');
            Ctl.Log('val=' + TP.FInt.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        TP.Close();
        Check('t:Int=5(x7);sb:Int=7(x7);eb:Int=7(x7);c:Int=7(x7);ea:Int=7(x7);sa:Int=7(x7);t:Int=7(x7);err=Validation error for Field: FInt,  Message = ''second'';');
    end;

    [Test]
    procedure ListExt_FieldInt_ErrorRun2_BySubAfter_OverValue2_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('error2', 'sa', 2, true);
        TP.OpenEdit();
        asserterror
        begin
            TP.FInt.SetValue(5);
            Ctl.Log('ret');
            Ctl.Log('val=' + TP.FInt.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        TP.Close();
        Check('t:Int=5(x7);sb:Int=5(x7);eb:Int=5(x7);c:Int=5(x7);ea:Int=5(x7);sa:Int=5(x7);t:Int=7(x7);sb:Int=7(x7);eb:Int=7(x7);c:Int=7(x7);ea:Int=7(x7);sa:Int=7(x7);err=Validation error for Field: FInt,  Message = ''second'';');
    end;

    [Test]
    [HandlerFunctions('RH_ReqExt_VarInt_WritesValue2_ByExtBefore_OverValue2_Twice')]
    procedure ReqExt_VarInt_WritesValue2_ByExtBefore_OverValue2_Twice()
    begin
        Setup('other', 'eb', 2, true);
        Report.RunModal(Report::"OVR RepX", true);
        Check('eb:Int=5;c:Int=7;ea:Int=7;eb:Int=7;c:Int=7;ea:Int=7;ret;val=7;');
    end;

    [RequestPageHandler]
    procedure RH_ReqExt_VarInt_WritesValue2_ByExtBefore_OverValue2_Twice(var RP: TestRequestPage "OVR RepX")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure ListExt_VarInt_WritesValue2_ByExtBefore_OverValue2_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('other', 'eb', 2, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('sb:Int=7(x7);eb:Int=5;c:Int=7;ea:Int=7;sa:Int=7(x7);sb:Int=7(x7);eb:Int=7;c:Int=7;ea:Int=7;sa:Int=7(x7);ret;val=7;');
    end;

    [Test]
    [HandlerFunctions('RH_ReqExt_VarInt_WritesValue2_ByExtAfter_OverValue2_Twice')]
    procedure ReqExt_VarInt_WritesValue2_ByExtAfter_OverValue2_Twice()
    begin
        Setup('other', 'ea', 2, true);
        Report.RunModal(Report::"OVR RepX", true);
        Check('eb:Int=5;c:Int=5;ea:Int=5;eb:Int=7;c:Int=7;ea:Int=7;ret;val=7;');
    end;

    [RequestPageHandler]
    procedure RH_ReqExt_VarInt_WritesValue2_ByExtAfter_OverValue2_Twice(var RP: TestRequestPage "OVR RepX")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure ListExt_VarInt_WritesValue2_ByExtAfter_OverValue2_Twice()
    var
        TP: TestPage "OVR ListX";
        Row: Record "OVR Row";
    begin
        Setup('other', 'ea', 2, true);
        TP.OpenEdit();
        TP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VInt.Value());
        TP.Close();
        Check('sb:Int=7(x7);eb:Int=5;c:Int=5;ea:Int=5;sa:Int=7(x7);sb:Int=7(x7);eb:Int=7;c:Int=7;ea:Int=7;sa:Int=7(x7);ret;val=7;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesBlank_Activate_Twice')]
    procedure RequestPage_VarInt_WritesBlank_Activate_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;c:Int=0;ret;val=0;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesBlank_Activate_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.Activate();
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesBlank_Lookup_Twice')]
    procedure RequestPage_VarInt_WritesBlank_Lookup_Twice()
    begin
        Setup('init', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('lookup;c:Int=5;c:Int=0;ret;val=0;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesBlank_Lookup_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VL.Lookup();
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VL.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldInt_WritesBlank_Activate_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.Activate();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=0(x0);c:Int=0(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure List_FieldInt_WritesBlank_Lookup_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FL.Lookup();
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FL.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FL, 0, 9));
        Check('lookup;c:Int=5;c:Int=0;ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure Card_FieldInt_WritesBlank_Activate_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.Activate();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=0;modify;db=0;');
    end;

    [Test]
    procedure Card_FieldInt_WritesBlank_Lookup_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('init', 'c', 0, true);
        TP.OpenEdit();
        TP.FL.Lookup();
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FL.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FL, 0, 9));
        Check('lookup;c:Int=5;ret;val=0;modify;db=0;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesValue2_AssistEdit_NoRun')]
    procedure RequestPage_VarInt_WritesValue2_AssistEdit_NoRun()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('assist;ret;val=5;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesValue2_AssistEdit_NoRun(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VL.AssistEdit();
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VL.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesValue2_DrillDown_NoRun')]
    procedure RequestPage_VarInt_WritesValue2_DrillDown_NoRun()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('drill;ret;val=5;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesValue2_DrillDown_NoRun(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VL.Drilldown();
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VL.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_ErrorRun2_OverValue2_Twice')]
    procedure RequestPage_VarInt_ErrorRun2_OverValue2_Twice()
    begin
        Setup('error2', 'c', 2, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;c:Int=7;err=Validation error for Field: VInt,  Message = ''second'';');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_ErrorRun2_OverValue2_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        asserterror
        begin
            RP.VInt.SetValue(5);
            Ctl.Log('ret');
            Ctl.Log('val=' + RP.VInt.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldInt_ErrorRun2_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('error2', 'c', 2, true);
        TP.OpenEdit();
        asserterror
        begin
            TP.FInt.SetValue(5);
            Ctl.Log('ret');
            Ctl.Log('val=' + TP.FInt.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        TP.Close();
        Check('t:Int=5(x7);c:Int=5(x7);t:Int=7(x7);c:Int=7(x7);err=Validation error for Field: FInt,  Message = ''second'';');
    end;

    [Test]
    procedure ListPart_VarInt_ErrorRun2_OverValue2_Twice()
    var
        TP: TestPage "OVR Host";
        Row: Record "OVR Row";
    begin
        Setup('error2', 'c', 2, true);
        TP.OpenEdit();
        asserterror
        begin
            TP.P.VInt.SetValue(5);
            Ctl.Log('ret');
            Ctl.Log('val=' + TP.P.VInt.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        TP.Close();
        Check('c:Int=5;c:Int=7;err=Validation error for Field: VInt,  Message = ''second'';');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarBool_ErrorRun2_Twice')]
    procedure RequestPage_VarBool_ErrorRun2_Twice()
    begin
        Setup('error2', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Bool=true;c:Bool=false;err=Validation error for Field: VBool,  Message = ''second'';');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarBool_ErrorRun2_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        asserterror
        begin
            RP.VBool.SetValue(true);
            Ctl.Log('ret');
            Ctl.Log('val=' + RP.VBool.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure Card_FieldInt_ErrorRun2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('error2', 'c', 0, true);
        TP.OpenEdit();
        asserterror
        begin
            TP.FInt.SetValue(5);
            Ctl.Log('ret');
            Ctl.Log('val=' + TP.FInt.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        TP.Close();
        Check('t:Int=5(x0);c:Int=5(x0);ret;val=7;err=NOERR;modify;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_ErrorRun1_Once')]
    procedure RequestPage_VarInt_ErrorRun1_Once()
    begin
        Setup('error1', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;err=Validation error for Field: VInt,  Message = ''second'';');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_ErrorRun1_Once(var RP: TestRequestPage "OVR Rep")
    begin
        asserterror
        begin
            RP.VInt.SetValue(5);
            Ctl.Log('ret');
            Ctl.Log('val=' + RP.VInt.Value());
            Error('NOERR');
        end;
        Ctl.Log('err=' + GetLastErrorText());
        RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WritesOnce_OverValue2_Twice')]
    procedure RequestPage_VarInt_WritesOnce_OverValue2_Twice()
    begin
        Setup('first', 'c', 2, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;c:Int=7;ret;val=7;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WritesOnce_OverValue2_Twice(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldInt_WritesOnce_OverValue2_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('first', 'c', 2, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x7);c:Int=5(x7);t:Int=7(x7);c:Int=7(x7);ret;val=7;modify;db=7;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_NewEachRun_OverValue2_Once')]
    procedure RequestPage_VarInt_NewEachRun_OverValue2_Once()
    begin
        Setup('incr', 'c', 2, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;ret;val=101;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_NewEachRun_OverValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldInt_NewEachRun_OverValue2_Once()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('incr', 'c', 2, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x7);c:Int=5(x7);ret;val=101;modify;db=101;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_WriteRestore_OverValue2_Once')]
    procedure RequestPage_VarInt_WriteRestore_OverValue2_Once()
    begin
        Setup('restore', 'c', 2, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;ret;val=5;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_WriteRestore_OverValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_FieldInt_WriteRestore_OverValue2_Once()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('restore', 'c', 2, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x7);c:Int=5(x7);ret;val=5;modify;db=5;');
    end;

    [Test]
    procedure List_FieldBool_Alternates_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('alt', 'c', 0, true);
        TP.OpenEdit();
        TP.FBool.SetValue(true);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FBool.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FBool, 0, 9));
        Check('t:Bool=true(xfalse);c:Bool=true(xfalse);t:Bool=false(xfalse);c:Bool=false(xfalse);ret;val=Yes;modify;db=true;');
    end;

    [Test]
    procedure List_VarBool_NewEachRun_Twice()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('incr', 'c', 0, true);
        TP.OpenEdit();
        TP.VBool.SetValue(true);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.VBool.Value());
        TP.Close();
        Check('c:Bool=true;c:Bool=false;ret;val=Yes;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_VarInt_OtherControl_Once')]
    procedure RequestPage_VarInt_OtherControl_Once()
    begin
        Setup('otherctl', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:Int=5;ret;val=5;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_VarInt_OtherControl_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.VInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.VInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure Card_FieldInt_RecValidate_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('valsame', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=5(x0);ret;val=5;modify;db=5;');
    end;

    [Test]
    procedure Card_FieldInt_RecValidate2_Once()
    var
        TP: TestPage "OVR Card";
        Row: Record "OVR Row";
    begin
        Setup('valother', 'c', 0, true);
        TP.OpenEdit();
        TP.FInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.FInt.Value());
        TP.Close();
        if Row.Get(1) then
            Ctl.Log('db=' + Format(Row.FInt, 0, 9));
        Check('t:Int=5(x0);c:Int=5(x0);t:Int=7(x0);ret;val=7;modify;db=7;');
    end;

    [Test]
    [HandlerFunctions('RH_RequestPage_ExprInt_WritesValue2_Once')]
    procedure RequestPage_ExprInt_WritesValue2_Once()
    begin
        Setup('other', 'c', 0, true);
        Report.RunModal(Report::"OVR Rep", true);
        Check('c:E=0;ret;val=7;');
    end;

    [RequestPageHandler]
    procedure RH_RequestPage_ExprInt_WritesValue2_Once(var RP: TestRequestPage "OVR Rep")
    begin
        RP.EInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + RP.EInt.Value());
        RP.Cancel().Invoke();
    end;

    [Test]
    procedure List_ExprInt_WritesValue2_Once()
    var
        TP: TestPage "OVR List";
        Row: Record "OVR Row";
    begin
        Setup('other', 'c', 0, true);
        TP.OpenEdit();
        TP.EInt.SetValue(5);
        Ctl.Log('ret');
        Ctl.Log('val=' + TP.EInt.Value());
        TP.Close();
        Check('c:E=0;ret;val=7;');
    end;
}
