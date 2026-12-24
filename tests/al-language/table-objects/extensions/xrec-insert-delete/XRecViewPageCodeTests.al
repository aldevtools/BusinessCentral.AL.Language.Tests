// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XRecViewPageCodeObjects.al
// Probe (al-runner issue 11090): a view (filters, key, direction, MarkedOnly, filter group, SetLoadFields) written on Rec or on
//   xRec in page code (page, control and page extension triggers, actions) and in the row code of DeleteAll(true) and
//   ModifyAll(.., true). Each cell writes once, at one place, and reads both records there and in all later code.
// Measured on BC 28.5: Rec and xRec have one view in every place. In DeleteAll and ModifyAll the loop follows a view written
//   through Rec, not one written through xRec, and the caller's record keeps its own view.
// Not measured: OnDeleteRecord (a test page cannot delete a row), temporary records, page parts.
// BC versions: 27, 28, 29 (measured on 28.5)

codeunit 72643 "XPV Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "XPV Log";
        Observer: Codeunit "Probe Observer";

    local procedure Setup()
    var
        R: Record "XPV Row";
        I: Integer;
    begin
        Log.Reset();
        R.DeleteAll();
        for I := 1 to 3 do begin
            R.Init();
            R.Code := 'R' + Format(I);
            R.K := 'K';
            R.Insert();
        end;
    end;

    // A page flow may end in an error of the test page (a filter that hides the row); the cell asserts what the log saw.
    local procedure PageCell(Write: Text; Mode: Text; Expected: Text)
    begin
        Setup();
        Log.SetMode(Mode);
        asserterror begin
            case Mode.Split(':').Get(1) of
                'card':
                    CardFlow();
                'list':
                    ListFlow();
                'bare':
                    BareFlow();
            end;
            Error('done');
        end;
        Observer.Observe(Write, Log.Summary());
        Observer.Expect(Write, Expected);
    end;

    local procedure RowCell(Write: Text; Mode: Text; Expected: Text)
    var
        R: Record "XPV Row";
        Seen: Text;
    begin
        Setup();
        Log.SetMode(Mode);
        if Mode.StartsWith('rowdel') then
            R.DeleteAll(true)
        else
            R.ModifyAll(Amount, 9, true);
        Seen := ' ; caller ' + R.GetFilters() + '|' + R.CurrentKey() + '|' + Format(R.Ascending()) + '|' + Format(R.MarkedOnly()) + ' ; rows';
        Seen := Log.Summary() + Seen;
        Log.SetMode('');
        R.Reset();
        if R.FindSet() then
            repeat
                Seen += ' ' + R.Code + '=' + Format(R.Amount);
            until R.Next() = 0;
        Observer.Observe(Write, Seen);
        Observer.Expect(Write, Expected);
    end;

    local procedure CardFlow()
    var
        P: TestPage "XPV Card";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.Nm.SetValue('M');
        P.LU.Lookup();
        P.AE.AssistEdit();
        P.DD.Drilldown();
        P.Act.Invoke();
        P.XAct.Invoke();
        P.GoToKey('R2');
        P.New();
        P.CodeF.SetValue('R9');
        P.KF.SetValue('K');
        P.Close();
    end;

    local procedure BareFlow()
    var
        P: TestPage "XPV Bare";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.Nm.SetValue('M');
        P.Act.Invoke();
        P.Close();
    end;

    local procedure ListFlow()
    var
        P: TestPage "XPV List";
    begin
        P.OpenEdit();
        P.GoToKey('R1');
        P.Nm.SetValue('M');
        P.LU.Lookup();
        P.AE.AssistEdit();
        P.DD.Drilldown();
        P.Act.Invoke();
        P.XAct.Invoke();
        P.GoToKey('R2');
        P.New();
        P.CodeF.SetValue('R9');
        P.KF.SetValue('K');
        P.Close();
    end;
    [Test]
    procedure Card_none()
    begin
        PageCell('none', 'card:-:r:none', 'one view, no write');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OO_r()
    begin
        PageCell('setrange', 'card:OO:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:OO:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:OO:r:setkey', 'one view #K');
        PageCell('desc', 'card:OO:r:desc', 'one view #desc');
        PageCell('mark', 'card:OO:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:OO:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:OO:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OO_x()
    begin
        PageCell('setrange', 'card:OO:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:OO:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:OO:x:setkey', 'one view #K');
        PageCell('desc', 'card:OO:x:desc', 'one view #desc');
        PageCell('mark', 'card:OO:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:OO:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:OO:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_XOO_r()
    begin
        PageCell('setrange', 'card:XOO:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:XOO:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:XOO:r:setkey', 'one view #K');
        PageCell('desc', 'card:XOO:r:desc', 'one view #desc');
        PageCell('mark', 'card:XOO:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:XOO:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:XOO:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_XOO_x()
    begin
        PageCell('setrange', 'card:XOO:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:XOO:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:XOO:x:setkey', 'one view #K');
        PageCell('desc', 'card:XOO:x:desc', 'one view #desc');
        PageCell('mark', 'card:XOO:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:XOO:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:XOO:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_GR_r()
    begin
        PageCell('setrange', 'card:GR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:GR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:GR:r:setkey', 'one view #K');
        PageCell('desc', 'card:GR:r:desc', 'one view #desc');
        PageCell('mark', 'card:GR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:GR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:GR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_GR_x()
    begin
        PageCell('setrange', 'card:GR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:GR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:GR:x:setkey', 'one view #K');
        PageCell('desc', 'card:GR:x:desc', 'one view #desc');
        PageCell('mark', 'card:GR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:GR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:GR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CR_r()
    begin
        PageCell('setrange', 'card:CR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:CR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:CR:r:setkey', 'one view #K');
        PageCell('desc', 'card:CR:r:desc', 'one view #desc');
        PageCell('mark', 'card:CR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:CR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:CR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CR_x()
    begin
        PageCell('setrange', 'card:CR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:CR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:CR:x:setkey', 'one view #K');
        PageCell('desc', 'card:CR:x:desc', 'one view #desc');
        PageCell('mark', 'card:CR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:CR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:CR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NR_r()
    begin
        PageCell('setrange', 'card:NR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:NR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:NR:r:setkey', 'one view #K');
        PageCell('desc', 'card:NR:r:desc', 'one view #desc');
        PageCell('mark', 'card:NR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:NR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:NR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_NR_x()
    begin
        PageCell('setrange', 'card:NR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:NR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:NR:x:setkey', 'one view #K');
        PageCell('desc', 'card:NR:x:desc', 'one view #desc');
        PageCell('mark', 'card:NR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:NR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:NR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_IR_r()
    begin
        PageCell('setrange', 'card:IR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:IR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:IR:r:setkey', 'one view #K');
        PageCell('desc', 'card:IR:r:desc', 'one view #desc');
        PageCell('mark', 'card:IR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:IR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:IR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_IR_x()
    begin
        PageCell('setrange', 'card:IR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:IR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:IR:x:setkey', 'one view #K');
        PageCell('desc', 'card:IR:x:desc', 'one view #desc');
        PageCell('mark', 'card:IR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:IR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:IR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_MR_r()
    begin
        PageCell('setrange', 'card:MR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:MR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:MR:r:setkey', 'one view #K');
        PageCell('desc', 'card:MR:r:desc', 'one view #desc');
        PageCell('mark', 'card:MR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:MR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:MR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_MR_x()
    begin
        PageCell('setrange', 'card:MR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:MR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:MR:x:setkey', 'one view #K');
        PageCell('desc', 'card:MR:x:desc', 'one view #desc');
        PageCell('mark', 'card:MR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:MR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:MR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_QC_r()
    begin
        PageCell('setrange', 'card:QC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:QC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:QC:r:setkey', 'one view #K');
        PageCell('desc', 'card:QC:r:desc', 'one view #desc');
        PageCell('mark', 'card:QC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:QC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:QC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_QC_x()
    begin
        PageCell('setrange', 'card:QC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:QC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:QC:x:setkey', 'one view #K');
        PageCell('desc', 'card:QC:x:desc', 'one view #desc');
        PageCell('mark', 'card:QC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:QC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:QC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CL_r()
    begin
        PageCell('setrange', 'card:CL:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:CL:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:CL:r:setkey', 'one view #K');
        PageCell('desc', 'card:CL:r:desc', 'one view #desc');
        PageCell('mark', 'card:CL:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:CL:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:CL:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_CL_x()
    begin
        PageCell('setrange', 'card:CL:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:CL:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:CL:x:setkey', 'one view #K');
        PageCell('desc', 'card:CL:x:desc', 'one view #desc');
        PageCell('mark', 'card:CL:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:CL:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:CL:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AC_r()
    begin
        PageCell('setrange', 'card:AC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:AC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:AC:r:setkey', 'one view #K');
        PageCell('desc', 'card:AC:r:desc', 'one view #desc');
        PageCell('mark', 'card:AC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:AC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:AC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AC_x()
    begin
        PageCell('setrange', 'card:AC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:AC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:AC:x:setkey', 'one view #K');
        PageCell('desc', 'card:AC:x:desc', 'one view #desc');
        PageCell('mark', 'card:AC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:AC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:AC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_XAC_r()
    begin
        PageCell('setrange', 'card:XAC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:XAC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:XAC:r:setkey', 'one view #K');
        PageCell('desc', 'card:XAC:r:desc', 'one view #desc');
        PageCell('mark', 'card:XAC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:XAC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:XAC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_XAC_x()
    begin
        PageCell('setrange', 'card:XAC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:XAC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:XAC:x:setkey', 'one view #K');
        PageCell('desc', 'card:XAC:x:desc', 'one view #desc');
        PageCell('mark', 'card:XAC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:XAC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:XAC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_VA_r()
    begin
        PageCell('setrange', 'card:VA:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:VA:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:VA:r:setkey', 'one view #K');
        PageCell('desc', 'card:VA:r:desc', 'one view #desc');
        PageCell('mark', 'card:VA:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:VA:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:VA:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_VA_x()
    begin
        PageCell('setrange', 'card:VA:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:VA:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:VA:x:setkey', 'one view #K');
        PageCell('desc', 'card:VA:x:desc', 'one view #desc');
        PageCell('mark', 'card:VA:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:VA:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:VA:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LU_r()
    begin
        PageCell('setrange', 'card:LU:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:LU:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:LU:r:setkey', 'one view #K');
        PageCell('desc', 'card:LU:r:desc', 'one view #desc');
        PageCell('mark', 'card:LU:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:LU:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:LU:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_LU_x()
    begin
        PageCell('setrange', 'card:LU:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:LU:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:LU:x:setkey', 'one view #K');
        PageCell('desc', 'card:LU:x:desc', 'one view #desc');
        PageCell('mark', 'card:LU:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:LU:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:LU:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AE_r()
    begin
        PageCell('setrange', 'card:AE:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:AE:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:AE:r:setkey', 'one view #K');
        PageCell('desc', 'card:AE:r:desc', 'one view #desc');
        PageCell('mark', 'card:AE:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:AE:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:AE:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_AE_x()
    begin
        PageCell('setrange', 'card:AE:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:AE:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:AE:x:setkey', 'one view #K');
        PageCell('desc', 'card:AE:x:desc', 'one view #desc');
        PageCell('mark', 'card:AE:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:AE:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:AE:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DD_r()
    begin
        PageCell('setrange', 'card:DD:r:setrange', 'one view K: K');
        PageCell('setfilter', 'card:DD:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:DD:r:setkey', 'one view #K');
        PageCell('desc', 'card:DD:r:desc', 'one view #desc');
        PageCell('mark', 'card:DD:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:DD:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:DD:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Card_DD_x()
    begin
        PageCell('setrange', 'card:DD:x:setrange', 'one view K: K');
        PageCell('setfilter', 'card:DD:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'card:DD:x:setkey', 'one view #K');
        PageCell('desc', 'card:DD:x:desc', 'one view #desc');
        PageCell('mark', 'card:DD:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'card:DD:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'card:DD:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_VA_r()
    begin
        PageCell('setrange', 'bare:VA:r:setrange', 'one view K: K');
        PageCell('setfilter', 'bare:VA:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'bare:VA:r:setkey', 'one view #K');
        PageCell('desc', 'bare:VA:r:desc', 'one view #desc');
        PageCell('mark', 'bare:VA:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'bare:VA:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'bare:VA:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_VA_x()
    begin
        PageCell('setrange', 'bare:VA:x:setrange', 'one view K: K');
        PageCell('setfilter', 'bare:VA:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'bare:VA:x:setkey', 'one view #K');
        PageCell('desc', 'bare:VA:x:desc', 'one view #desc');
        PageCell('mark', 'bare:VA:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'bare:VA:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'bare:VA:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_AC_r()
    begin
        PageCell('setrange', 'bare:AC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'bare:AC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'bare:AC:r:setkey', 'one view #K');
        PageCell('desc', 'bare:AC:r:desc', 'one view #desc');
        PageCell('mark', 'bare:AC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'bare:AC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'bare:AC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_AC_x()
    begin
        PageCell('setrange', 'bare:AC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'bare:AC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'bare:AC:x:setkey', 'one view #K');
        PageCell('desc', 'bare:AC:x:desc', 'one view #desc');
        PageCell('mark', 'bare:AC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'bare:AC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'bare:AC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_QC_r()
    begin
        PageCell('setrange', 'bare:QC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'bare:QC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'bare:QC:r:setkey', 'one view #K');
        PageCell('desc', 'bare:QC:r:desc', 'one view #desc');
        PageCell('mark', 'bare:QC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'bare:QC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'bare:QC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Bare_QC_x()
    begin
        PageCell('setrange', 'bare:QC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'bare:QC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'bare:QC:x:setkey', 'one view #K');
        PageCell('desc', 'bare:QC:x:desc', 'one view #desc');
        PageCell('mark', 'bare:QC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'bare:QC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'bare:QC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_none()
    begin
        PageCell('none', 'list:-:r:none', 'one view, no write');
        Observer.Verify();
    end;

    [Test]
    procedure List_OO_r()
    begin
        PageCell('setrange', 'list:OO:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:OO:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:OO:r:setkey', 'one view #K');
        PageCell('desc', 'list:OO:r:desc', 'one view #desc');
        PageCell('mark', 'list:OO:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:OO:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:OO:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_OO_x()
    begin
        PageCell('setrange', 'list:OO:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:OO:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:OO:x:setkey', 'one view #K');
        PageCell('desc', 'list:OO:x:desc', 'one view #desc');
        PageCell('mark', 'list:OO:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:OO:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:OO:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_XOO_r()
    begin
        PageCell('setrange', 'list:XOO:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:XOO:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:XOO:r:setkey', 'one view #K');
        PageCell('desc', 'list:XOO:r:desc', 'one view #desc');
        PageCell('mark', 'list:XOO:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:XOO:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:XOO:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_XOO_x()
    begin
        PageCell('setrange', 'list:XOO:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:XOO:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:XOO:x:setkey', 'one view #K');
        PageCell('desc', 'list:XOO:x:desc', 'one view #desc');
        PageCell('mark', 'list:XOO:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:XOO:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:XOO:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_GR_r()
    begin
        PageCell('setrange', 'list:GR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:GR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:GR:r:setkey', 'one view #K');
        PageCell('desc', 'list:GR:r:desc', 'one view #desc');
        PageCell('mark', 'list:GR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:GR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:GR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_GR_x()
    begin
        PageCell('setrange', 'list:GR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:GR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:GR:x:setkey', 'one view #K');
        PageCell('desc', 'list:GR:x:desc', 'one view #desc');
        PageCell('mark', 'list:GR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:GR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:GR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_CR_r()
    begin
        PageCell('setrange', 'list:CR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:CR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:CR:r:setkey', 'one view #K');
        PageCell('desc', 'list:CR:r:desc', 'one view #desc');
        PageCell('mark', 'list:CR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:CR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:CR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_CR_x()
    begin
        PageCell('setrange', 'list:CR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:CR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:CR:x:setkey', 'one view #K');
        PageCell('desc', 'list:CR:x:desc', 'one view #desc');
        PageCell('mark', 'list:CR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:CR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:CR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_NR_r()
    begin
        PageCell('setrange', 'list:NR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:NR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:NR:r:setkey', 'one view #K');
        PageCell('desc', 'list:NR:r:desc', 'one view #desc');
        PageCell('mark', 'list:NR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:NR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:NR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_NR_x()
    begin
        PageCell('setrange', 'list:NR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:NR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:NR:x:setkey', 'one view #K');
        PageCell('desc', 'list:NR:x:desc', 'one view #desc');
        PageCell('mark', 'list:NR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:NR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:NR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_IR_r()
    begin
        PageCell('setrange', 'list:IR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:IR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:IR:r:setkey', 'one view #K');
        PageCell('desc', 'list:IR:r:desc', 'one view #desc');
        PageCell('mark', 'list:IR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:IR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:IR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_IR_x()
    begin
        PageCell('setrange', 'list:IR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:IR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:IR:x:setkey', 'one view #K');
        PageCell('desc', 'list:IR:x:desc', 'one view #desc');
        PageCell('mark', 'list:IR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:IR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:IR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_MR_r()
    begin
        PageCell('setrange', 'list:MR:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:MR:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:MR:r:setkey', 'one view #K');
        PageCell('desc', 'list:MR:r:desc', 'one view #desc');
        PageCell('mark', 'list:MR:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:MR:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:MR:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_MR_x()
    begin
        PageCell('setrange', 'list:MR:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:MR:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:MR:x:setkey', 'one view #K');
        PageCell('desc', 'list:MR:x:desc', 'one view #desc');
        PageCell('mark', 'list:MR:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:MR:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:MR:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_QC_r()
    begin
        PageCell('setrange', 'list:QC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:QC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:QC:r:setkey', 'one view #K');
        PageCell('desc', 'list:QC:r:desc', 'one view #desc');
        PageCell('mark', 'list:QC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:QC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:QC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_QC_x()
    begin
        PageCell('setrange', 'list:QC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:QC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:QC:x:setkey', 'one view #K');
        PageCell('desc', 'list:QC:x:desc', 'one view #desc');
        PageCell('mark', 'list:QC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:QC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:QC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_CL_r()
    begin
        PageCell('setrange', 'list:CL:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:CL:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:CL:r:setkey', 'one view #K');
        PageCell('desc', 'list:CL:r:desc', 'one view #desc');
        PageCell('mark', 'list:CL:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:CL:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:CL:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_CL_x()
    begin
        PageCell('setrange', 'list:CL:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:CL:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:CL:x:setkey', 'one view #K');
        PageCell('desc', 'list:CL:x:desc', 'one view #desc');
        PageCell('mark', 'list:CL:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:CL:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:CL:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_AC_r()
    begin
        PageCell('setrange', 'list:AC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:AC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:AC:r:setkey', 'one view #K');
        PageCell('desc', 'list:AC:r:desc', 'one view #desc');
        PageCell('mark', 'list:AC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:AC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:AC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_AC_x()
    begin
        PageCell('setrange', 'list:AC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:AC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:AC:x:setkey', 'one view #K');
        PageCell('desc', 'list:AC:x:desc', 'one view #desc');
        PageCell('mark', 'list:AC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:AC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:AC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_XAC_r()
    begin
        PageCell('setrange', 'list:XAC:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:XAC:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:XAC:r:setkey', 'one view #K');
        PageCell('desc', 'list:XAC:r:desc', 'one view #desc');
        PageCell('mark', 'list:XAC:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:XAC:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:XAC:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_XAC_x()
    begin
        PageCell('setrange', 'list:XAC:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:XAC:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:XAC:x:setkey', 'one view #K');
        PageCell('desc', 'list:XAC:x:desc', 'one view #desc');
        PageCell('mark', 'list:XAC:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:XAC:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:XAC:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_VA_r()
    begin
        PageCell('setrange', 'list:VA:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:VA:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:VA:r:setkey', 'one view #K');
        PageCell('desc', 'list:VA:r:desc', 'one view #desc');
        PageCell('mark', 'list:VA:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:VA:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:VA:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_VA_x()
    begin
        PageCell('setrange', 'list:VA:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:VA:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:VA:x:setkey', 'one view #K');
        PageCell('desc', 'list:VA:x:desc', 'one view #desc');
        PageCell('mark', 'list:VA:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:VA:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:VA:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_LU_r()
    begin
        PageCell('setrange', 'list:LU:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:LU:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:LU:r:setkey', 'one view #K');
        PageCell('desc', 'list:LU:r:desc', 'one view #desc');
        PageCell('mark', 'list:LU:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:LU:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:LU:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_LU_x()
    begin
        PageCell('setrange', 'list:LU:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:LU:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:LU:x:setkey', 'one view #K');
        PageCell('desc', 'list:LU:x:desc', 'one view #desc');
        PageCell('mark', 'list:LU:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:LU:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:LU:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_AE_r()
    begin
        PageCell('setrange', 'list:AE:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:AE:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:AE:r:setkey', 'one view #K');
        PageCell('desc', 'list:AE:r:desc', 'one view #desc');
        PageCell('mark', 'list:AE:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:AE:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:AE:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_AE_x()
    begin
        PageCell('setrange', 'list:AE:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:AE:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:AE:x:setkey', 'one view #K');
        PageCell('desc', 'list:AE:x:desc', 'one view #desc');
        PageCell('mark', 'list:AE:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:AE:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:AE:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_DD_r()
    begin
        PageCell('setrange', 'list:DD:r:setrange', 'one view K: K');
        PageCell('setfilter', 'list:DD:r:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:DD:r:setkey', 'one view #K');
        PageCell('desc', 'list:DD:r:desc', 'one view #desc');
        PageCell('mark', 'list:DD:r:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:DD:r:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:DD:r:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure List_DD_x()
    begin
        PageCell('setrange', 'list:DD:x:setrange', 'one view K: K');
        PageCell('setfilter', 'list:DD:x:setfilter', 'one view K: K*');
        PageCell('setkey', 'list:DD:x:setkey', 'one view #K');
        PageCell('desc', 'list:DD:x:desc', 'one view #desc');
        PageCell('mark', 'list:DD:x:mark', 'one view Marked: Yes#mk');
        PageCell('fg2', 'list:DD:x:fg2', 'one view +g2 K: K');
        PageCell('load', 'list:DD:x:load', 'one view ');
        Observer.Verify();
    end;

    [Test]
    procedure Rowdel_none()
    begin
        RowCell('none', 'rowdel:-:r:none', 'one view, no write ; caller |Code|Yes|No ; rows');
        Observer.Verify();
    end;

    [Test]
    procedure Rowdel_TD_r()
    begin
        RowCell('setrange', 'rowdel:TD:r:setrange', 'one view K: K ; caller |Code|Yes|No ; rows');
        RowCell('setfilter', 'rowdel:TD:r:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows');
        RowCell('setkey', 'rowdel:TD:r:setkey', 'one view #K ; caller |Code|Yes|No ; rows');
        RowCell('desc', 'rowdel:TD:r:desc', 'one view #desc ; caller |Code|Yes|No ; rows R2=0 R3=0');
        RowCell('mark', 'rowdel:TD:r:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R2=0 R3=0');
        RowCell('fg2', 'rowdel:TD:r:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows');
        RowCell('load', 'rowdel:TD:r:load', 'one view  ; caller |Code|Yes|No ; rows');
        RowCell('excl', 'rowdel:TD:r:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R3=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rowdel_TD_x()
    begin
        RowCell('setrange', 'rowdel:TD:x:setrange', 'one view K: K ; caller |Code|Yes|No ; rows');
        RowCell('setfilter', 'rowdel:TD:x:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows');
        RowCell('setkey', 'rowdel:TD:x:setkey', 'one view #K ; caller |Code|Yes|No ; rows');
        RowCell('desc', 'rowdel:TD:x:desc', 'one view #desc ; caller |Code|Yes|No ; rows');
        RowCell('mark', 'rowdel:TD:x:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows');
        RowCell('fg2', 'rowdel:TD:x:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows');
        RowCell('load', 'rowdel:TD:x:load', 'one view  ; caller |Code|Yes|No ; rows');
        RowCell('excl', 'rowdel:TD:x:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows');
        Observer.Verify();
    end;

    [Test]
    procedure Rowdel_BD_r()
    begin
        RowCell('setrange', 'rowdel:BD:r:setrange', 'one view K: K ; caller |Code|Yes|No ; rows');
        RowCell('setfilter', 'rowdel:BD:r:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows');
        RowCell('setkey', 'rowdel:BD:r:setkey', 'one view #K ; caller |Code|Yes|No ; rows');
        RowCell('desc', 'rowdel:BD:r:desc', 'one view #desc ; caller |Code|Yes|No ; rows R2=0 R3=0');
        RowCell('mark', 'rowdel:BD:r:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R2=0 R3=0');
        RowCell('fg2', 'rowdel:BD:r:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows');
        RowCell('load', 'rowdel:BD:r:load', 'one view  ; caller |Code|Yes|No ; rows');
        RowCell('excl', 'rowdel:BD:r:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R3=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rowdel_AD_r()
    begin
        RowCell('setrange', 'rowdel:AD:r:setrange', 'one view K: K ; caller |Code|Yes|No ; rows');
        RowCell('setfilter', 'rowdel:AD:r:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows');
        RowCell('setkey', 'rowdel:AD:r:setkey', 'one view #K ; caller |Code|Yes|No ; rows');
        RowCell('desc', 'rowdel:AD:r:desc', 'one view #desc ; caller |Code|Yes|No ; rows R2=0 R3=0');
        RowCell('mark', 'rowdel:AD:r:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R2=0 R3=0');
        RowCell('fg2', 'rowdel:AD:r:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows');
        RowCell('load', 'rowdel:AD:r:load', 'one view  ; caller |Code|Yes|No ; rows');
        RowCell('excl', 'rowdel:AD:r:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R3=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rowmod_none()
    begin
        RowCell('none', 'rowmod:-:r:none', 'one view, no write ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        Observer.Verify();
    end;

    [Test]
    procedure Rowmod_TM_r()
    begin
        RowCell('setrange', 'rowmod:TM:r:setrange', 'one view K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setfilter', 'rowmod:TM:r:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setkey', 'rowmod:TM:r:setkey', 'one view #K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('desc', 'rowmod:TM:r:desc', 'one view #desc ; caller |Code|Yes|No ; rows R1=9 R2=0 R3=0');
        RowCell('mark', 'rowmod:TM:r:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R1=9 R2=0 R3=0');
        RowCell('fg2', 'rowmod:TM:r:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('load', 'rowmod:TM:r:load', 'one view  ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('excl', 'rowmod:TM:r:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rowmod_TM_x()
    begin
        RowCell('setrange', 'rowmod:TM:x:setrange', 'one view K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setfilter', 'rowmod:TM:x:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setkey', 'rowmod:TM:x:setkey', 'one view #K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('desc', 'rowmod:TM:x:desc', 'one view #desc ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('mark', 'rowmod:TM:x:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('fg2', 'rowmod:TM:x:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('load', 'rowmod:TM:x:load', 'one view  ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('excl', 'rowmod:TM:x:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        Observer.Verify();
    end;

    [Test]
    procedure Rowmod_BM_r()
    begin
        RowCell('setrange', 'rowmod:BM:r:setrange', 'one view K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setfilter', 'rowmod:BM:r:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setkey', 'rowmod:BM:r:setkey', 'one view #K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('desc', 'rowmod:BM:r:desc', 'one view #desc ; caller |Code|Yes|No ; rows R1=9 R2=0 R3=0');
        RowCell('mark', 'rowmod:BM:r:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R1=9 R2=0 R3=0');
        RowCell('fg2', 'rowmod:BM:r:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('load', 'rowmod:BM:r:load', 'one view  ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('excl', 'rowmod:BM:r:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rowmod_BM_x()
    begin
        RowCell('setrange', 'rowmod:BM:x:setrange', 'one view K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setfilter', 'rowmod:BM:x:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setkey', 'rowmod:BM:x:setkey', 'one view #K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('desc', 'rowmod:BM:x:desc', 'one view #desc ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('mark', 'rowmod:BM:x:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('fg2', 'rowmod:BM:x:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('load', 'rowmod:BM:x:load', 'one view  ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('excl', 'rowmod:BM:x:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        Observer.Verify();
    end;

    [Test]
    procedure Rowmod_AM_r()
    begin
        RowCell('setrange', 'rowmod:AM:r:setrange', 'one view K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setfilter', 'rowmod:AM:r:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setkey', 'rowmod:AM:r:setkey', 'one view #K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('desc', 'rowmod:AM:r:desc', 'one view #desc ; caller |Code|Yes|No ; rows R1=9 R2=0 R3=0');
        RowCell('mark', 'rowmod:AM:r:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R1=9 R2=0 R3=0');
        RowCell('fg2', 'rowmod:AM:r:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('load', 'rowmod:AM:r:load', 'one view  ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('excl', 'rowmod:AM:r:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rowmod_AM_x()
    begin
        RowCell('setrange', 'rowmod:AM:x:setrange', 'one view K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setfilter', 'rowmod:AM:x:setfilter', 'one view K: K* ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('setkey', 'rowmod:AM:x:setkey', 'one view #K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('desc', 'rowmod:AM:x:desc', 'one view #desc ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('mark', 'rowmod:AM:x:mark', 'one view Marked: Yes#mk ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('fg2', 'rowmod:AM:x:fg2', 'one view +g2 K: K ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('load', 'rowmod:AM:x:load', 'one view  ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        RowCell('excl', 'rowmod:AM:x:excl', 'one view Code: R1..R2 ; caller |Code|Yes|No ; rows R1=9 R2=9 R3=9');
        Observer.Verify();
    end;
}
