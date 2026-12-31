// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testfield-value-method
// Scope: in-scope
// Probe: measured as a standalone app on a local BC 28.5 service tier; every expected string below is what that tier produced.
// Facts: after TestPage.New, what a control bound to an expression shows: H a page variable, R and N fields of a record
// variable (N not editable), F a variable that a page procedure computes, E a call of a page procedure. The bracket is
// [H|R|N|F|E]. It is read right after New and again after every step.
// Steps: h = H 5, x = N 7, n = the row field Name, u = a row field whose OnValidate calls CurrPage.Update,
// w = a row field whose OnValidate changes H, R, N and F without CurrPage.Update. Di = DelayedInsert, Instant = without it,
// Tracking = the shape of Item Tracking Lines. Edit = OpenEdit, Modal = RunModal and a ModalPageHandler.
// Not measured: BC 27.5 and 29.0 (the corpus CI checks them); values other than Decimal; an array element; Card, List,
// ListPart and Document pages; OpenNew, OpenView and Trap; a modal page closed by another action than OK.
// BC versions: 28 (27 and 29 by CI)

codeunit 51941 "TPG ExprReadAfterNew Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "SVR Log";
        Steps: Text;

    [Test] procedure Di_Edit_NoStep() begin Di('', Start() + 'rows=1; '); end;
    [Test] procedure Di_Edit_PageVariable() begin Di('h', Start() + 'vH; h[5.00|22.00|23.00|300.00|500.00]; rows=1; '); end;
    [Test] procedure Di_Edit_NotEditableControl() begin Di('x', Start() + 'vN; x[21.00|22.00|7.00|300.00|500.00]; rows=1; '); end;
    [Test] procedure Di_Edit_Name() begin Di('n', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; rows=2; '); end;
    [Test] procedure Di_Edit_NamePageVariable() begin Di('nh', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; vH; h[5.00|22.00|23.00|300.00|505.00]; MR; rows=2; '); end;
    [Test] procedure Di_Edit_Update() begin Di('u', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] procedure Di_Edit_UpdatePageVariable() begin Di('uh', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vH; h[5.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] procedure Di_Edit_UpdateNotEditable() begin Di('ux', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vN; x[21.00|22.00|7.00|501.00|501.00]; rows=2; '); end;
    [Test] procedure Di_Edit_UpdateTwiceNotEditableTwice() begin Di('uuxx', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vU; MR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; rows=2; '); end;
    [Test] procedure Di_Edit_ChangeByOtherControl() begin Di('w', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; rows=2; '); end;
    [Test] procedure Di_Edit_ChangePageVariable() begin Di('wh', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vH; h[5.00|32.00|33.00|400.00|500.00]; MR; rows=2; '); end;
    [Test] procedure Di_Edit_ChangeNotEditable() begin Di('wx', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vN; x[31.00|32.00|7.00|400.00|500.00]; MR; rows=2; '); end;

    [Test] procedure Instant_Edit_NoStep() begin Instant('', Start() + 'rows=1; '); end;
    [Test] procedure Instant_Edit_PageVariable() begin Instant('h', Start() + 'vH; h[5.00|22.00|23.00|300.00|500.00]; rows=1; '); end;
    [Test] procedure Instant_Edit_NotEditableControl() begin Instant('x', Start() + 'vN; x[21.00|22.00|7.00|300.00|500.00]; rows=1; '); end;
    [Test] procedure Instant_Edit_Name() begin Instant('n', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; rows=2; '); end;
    [Test] procedure Instant_Edit_NamePageVariable() begin Instant('nh', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; vH; h[5.00|22.00|23.00|300.00|505.00]; MR; rows=2; '); end;
    [Test] procedure Instant_Edit_Update() begin Instant('u', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] procedure Instant_Edit_UpdatePageVariable() begin Instant('uh', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vH; h[5.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] procedure Instant_Edit_UpdateNotEditable() begin Instant('ux', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vN; x[21.00|22.00|7.00|501.00|501.00]; rows=2; '); end;
    [Test] procedure Instant_Edit_UpdateTwiceNotEditableTwice() begin Instant('uuxx', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vU; MR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; rows=2; '); end;
    [Test] procedure Instant_Edit_ChangeByOtherControl() begin Instant('w', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; rows=2; '); end;
    [Test] procedure Instant_Edit_ChangePageVariable() begin Instant('wh', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vH; h[5.00|32.00|33.00|400.00|500.00]; MR; rows=2; '); end;
    [Test] procedure Instant_Edit_ChangeNotEditable() begin Instant('wx', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vN; x[31.00|32.00|7.00|400.00|500.00]; MR; rows=2; '); end;

    [Test] procedure Tracking_Edit_NoStep() begin Tracking('', Start() + 'rows=1; '); end;
    [Test] procedure Tracking_Edit_PageVariable() begin Tracking('h', Start() + 'vH; h[5.00|22.00|23.00|300.00|500.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_NotEditableControl() begin Tracking('x', Start() + 'vN; x[21.00|22.00|7.00|300.00|500.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_Name() begin Tracking('n', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; rows=1; '); end;
    [Test] procedure Tracking_Edit_NamePageVariable() begin Tracking('nh', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; vH; h[5.00|22.00|23.00|300.00|505.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_Update() begin Tracking('u', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_UpdatePageVariable() begin Tracking('uh', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vH; h[5.00|22.00|23.00|501.00|501.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_UpdateNotEditable() begin Tracking('ux', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vN; x[21.00|22.00|7.00|501.00|501.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_UpdateTwiceNotEditableTwice() begin Tracking('uuxx', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vU; MR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|701.00|501.00]; vN; x[21.00|22.00|7.00|701.00|501.00]; vN; x[21.00|22.00|7.00|701.00|501.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_ChangeByOtherControl() begin Tracking('w', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; rows=1; '); end;
    [Test] procedure Tracking_Edit_ChangePageVariable() begin Tracking('wh', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; vH; h[5.00|32.00|33.00|400.00|500.00]; rows=1; '); end;
    [Test] procedure Tracking_Edit_ChangeNotEditable() begin Tracking('wx', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; vN; x[31.00|32.00|7.00|400.00|500.00]; rows=1; '); end;

    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_NoStep() begin Modal(Page::"SVR Sheet", '', Start() + 'rows=1; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_PageVariable() begin Modal(Page::"SVR Sheet", 'h', Start() + 'vH; h[5.00|22.00|23.00|300.00|500.00]; rows=1; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_NotEditableControl() begin Modal(Page::"SVR Sheet", 'x', Start() + 'vN; x[21.00|22.00|7.00|300.00|500.00]; rows=1; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_Name() begin Modal(Page::"SVR Sheet", 'n', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_NamePageVariable() begin Modal(Page::"SVR Sheet", 'nh', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; vH; h[5.00|22.00|23.00|300.00|505.00]; MR; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_Update() begin Modal(Page::"SVR Sheet", 'u', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_UpdatePageVariable() begin Modal(Page::"SVR Sheet", 'uh', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vH; h[5.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_UpdateNotEditable() begin Modal(Page::"SVR Sheet", 'ux', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vN; x[21.00|22.00|7.00|501.00|501.00]; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_UpdateTwiceNotEditableTwice() begin Modal(Page::"SVR Sheet", 'uuxx', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vU; MR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_ChangeByOtherControl() begin Modal(Page::"SVR Sheet", 'w', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_ChangePageVariable() begin Modal(Page::"SVR Sheet", 'wh', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vH; h[5.00|32.00|33.00|400.00|500.00]; MR; rows=2; '); end;
    [Test] [HandlerFunctions('DiHandler')] procedure Di_Modal_ChangeNotEditable() begin Modal(Page::"SVR Sheet", 'wx', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vN; x[31.00|32.00|7.00|400.00|500.00]; MR; rows=2; '); end;

    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_NoStep() begin Modal(Page::"SVR Sheet Instant", '', Start() + 'rows=1; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_PageVariable() begin Modal(Page::"SVR Sheet Instant", 'h', Start() + 'vH; h[5.00|22.00|23.00|300.00|500.00]; rows=1; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_NotEditableControl() begin Modal(Page::"SVR Sheet Instant", 'x', Start() + 'vN; x[21.00|22.00|7.00|300.00|500.00]; rows=1; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_Name() begin Modal(Page::"SVR Sheet Instant", 'n', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_NamePageVariable() begin Modal(Page::"SVR Sheet Instant", 'nh', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; OI; vH; h[5.00|22.00|23.00|300.00|505.00]; MR; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_Update() begin Modal(Page::"SVR Sheet Instant", 'u', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_UpdatePageVariable() begin Modal(Page::"SVR Sheet Instant", 'uh', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vH; h[5.00|22.00|23.00|501.00|501.00]; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_UpdateNotEditable() begin Modal(Page::"SVR Sheet Instant", 'ux', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vN; x[21.00|22.00|7.00|501.00|501.00]; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_UpdateTwiceNotEditableTwice() begin Modal(Page::"SVR Sheet Instant", 'uuxx', Start() + 'vU; IR; OI; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vU; MR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; vN; x[21.00|22.00|7.00|702.00|502.00]; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_ChangeByOtherControl() begin Modal(Page::"SVR Sheet Instant", 'w', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_ChangePageVariable() begin Modal(Page::"SVR Sheet Instant", 'wh', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vH; h[5.00|32.00|33.00|400.00|500.00]; MR; rows=2; '); end;
    [Test] [HandlerFunctions('InstantHandler')] procedure Instant_Modal_ChangeNotEditable() begin Modal(Page::"SVR Sheet Instant", 'wx', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; OI; vN; x[31.00|32.00|7.00|400.00|500.00]; MR; rows=2; '); end;

    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_NoStep() begin Modal(Page::"SVR Sheet Tracking", '', Start() + 'rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_PageVariable() begin Modal(Page::"SVR Sheet Tracking", 'h', Start() + 'vH; h[5.00|22.00|23.00|300.00|500.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_NotEditableControl() begin Modal(Page::"SVR Sheet Tracking", 'x', Start() + 'vN; x[21.00|22.00|7.00|300.00|500.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_Name() begin Modal(Page::"SVR Sheet Tracking", 'n', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_NamePageVariable() begin Modal(Page::"SVR Sheet Tracking", 'nh', Start() + 'vName; n[21.00|22.00|23.00|300.00|505.00]; IR; vH; h[5.00|22.00|23.00|300.00|505.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_Update() begin Modal(Page::"SVR Sheet Tracking", 'u', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_UpdatePageVariable() begin Modal(Page::"SVR Sheet Tracking", 'uh', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vH; h[5.00|22.00|23.00|501.00|501.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_UpdateNotEditable() begin Modal(Page::"SVR Sheet Tracking", 'ux', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vN; x[21.00|22.00|7.00|501.00|501.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_UpdateTwiceNotEditableTwice() begin Modal(Page::"SVR Sheet Tracking", 'uuxx', Start() + 'vU; IR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|501.00|501.00]; vU; MR; agr; agr; agr; agr; agcr; u[21.00|22.00|23.00|701.00|501.00]; vN; x[21.00|22.00|7.00|701.00|501.00]; vN; x[21.00|22.00|7.00|701.00|501.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_ChangeByOtherControl() begin Modal(Page::"SVR Sheet Tracking", 'w', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_ChangePageVariable() begin Modal(Page::"SVR Sheet Tracking", 'wh', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; vH; h[5.00|32.00|33.00|400.00|500.00]; rows=1; '); end;
    [Test] [HandlerFunctions('TrackingHandler')] procedure Tracking_Modal_ChangeNotEditable() begin Modal(Page::"SVR Sheet Tracking", 'wx', Start() + 'vW; w[31.00|32.00|33.00|400.00|500.00]; IR; vN; x[31.00|32.00|7.00|400.00|500.00]; rows=1; '); end;

    local procedure Start(): Text
    begin
        exit('agr; agr; agcr; new; NR; agcr; [21.00|22.00|23.00|300.00|500.00]; ');
    end;

    local procedure Init(NewSteps: Text)
    var
        Line: Record "SVR Line";
    begin
        Line.DeleteAll();
        Line."No." := 1;
        Line.Name := 'one';
        Line.Insert();
        Commit();
        Log.Reset();
        Steps := NewSteps;
    end;

    local procedure Check(Expected: Text)
    var
        Line: Record "SVR Line";
    begin
        Log.Add(StrSubstNo('rows=%1', Line.Count()));
        Assert.AreEqual(Expected, Log.Get(), 'trigger and value log');
    end;

    local procedure Di(NewSteps: Text; Expected: Text)
    var
        P: TestPage "SVR Sheet";
    begin
        Init(NewSteps);
        P.OpenEdit();
        DiSteps(P);
        P.Close();
        Check(Expected);
    end;

    local procedure Instant(NewSteps: Text; Expected: Text)
    var
        P: TestPage "SVR Sheet Instant";
    begin
        Init(NewSteps);
        P.OpenEdit();
        InstantSteps(P);
        P.Close();
        Check(Expected);
    end;

    local procedure Tracking(NewSteps: Text; Expected: Text)
    var
        P: TestPage "SVR Sheet Tracking";
    begin
        Init(NewSteps);
        P.OpenEdit();
        TrackingSteps(P);
        P.Close();
        Check(Expected);
    end;

    local procedure Modal(PageId: Integer; NewSteps: Text; Expected: Text)
    begin
        Init(NewSteps);
        Page.RunModal(PageId);
        Check(Expected);
    end;

    [ModalPageHandler]
    procedure DiHandler(var P: TestPage "SVR Sheet")
    begin
        DiSteps(P);
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure InstantHandler(var P: TestPage "SVR Sheet Instant")
    begin
        InstantSteps(P);
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure TrackingHandler(var P: TestPage "SVR Sheet Tracking")
    begin
        TrackingSteps(P);
        P.OK().Invoke();
    end;

    local procedure DiSteps(var P: TestPage "SVR Sheet")
    var
        I: Integer;
    begin
        Log.Add('new');
        P.New();
        Log.Add(StrSubstNo('[%1|%2|%3|%4|%5]', P.H.Value, P.R.Value, P.N.Value, P.F.Value, P.E.Value));
        for I := 1 to StrLen(Steps) do begin
            case CopyStr(Steps, I, 1) of
                'h':
                    P.H.SetValue(5);
                'x':
                    P.N.SetValue(7);
                'n':
                    P.Name.SetValue('typed');
                'u':
                    P.U.SetValue(I);
                'w':
                    P.W.SetValue(I);
            end;
            Log.Add(StrSubstNo('%1[%2|%3|%4|%5|%6]', CopyStr(Steps, I, 1), P.H.Value, P.R.Value, P.N.Value, P.F.Value, P.E.Value));
        end;
    end;

    local procedure InstantSteps(var P: TestPage "SVR Sheet Instant")
    var
        I: Integer;
    begin
        Log.Add('new');
        P.New();
        Log.Add(StrSubstNo('[%1|%2|%3|%4|%5]', P.H.Value, P.R.Value, P.N.Value, P.F.Value, P.E.Value));
        for I := 1 to StrLen(Steps) do begin
            case CopyStr(Steps, I, 1) of
                'h':
                    P.H.SetValue(5);
                'x':
                    P.N.SetValue(7);
                'n':
                    P.Name.SetValue('typed');
                'u':
                    P.U.SetValue(I);
                'w':
                    P.W.SetValue(I);
            end;
            Log.Add(StrSubstNo('%1[%2|%3|%4|%5|%6]', CopyStr(Steps, I, 1), P.H.Value, P.R.Value, P.N.Value, P.F.Value, P.E.Value));
        end;
    end;

    local procedure TrackingSteps(var P: TestPage "SVR Sheet Tracking")
    var
        I: Integer;
    begin
        Log.Add('new');
        P.New();
        Log.Add(StrSubstNo('[%1|%2|%3|%4|%5]', P.H.Value, P.R.Value, P.N.Value, P.F.Value, P.E.Value));
        for I := 1 to StrLen(Steps) do begin
            case CopyStr(Steps, I, 1) of
                'h':
                    P.H.SetValue(5);
                'x':
                    P.N.SetValue(7);
                'n':
                    P.Name.SetValue('typed');
                'u':
                    P.U.SetValue(I);
                'w':
                    P.W.SetValue(I);
            end;
            Log.Add(StrSubstNo('%1[%2|%3|%4|%5|%6]', CopyStr(Steps, I, 1), P.H.Value, P.R.Value, P.N.Value, P.F.Value, P.E.Value));
        end;
    end;
}
