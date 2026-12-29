// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12427ListViewPages.al, the log "RN Log" in R12427CloseEdgePages.al
// Probe: al-runner issues 12427 and 12428: the built-in View action on a list without a card that was opened for edit.
//   Shapes: the row trigger on the page, in a page extension, or none; a subscriber at the open; an expression control; a
//   FlowField with and without triggers; a filter on the key or on another field; a write before View, also one that takes
//   the row out of the filter; the user-name FlowField (BC 29).
//   Each test asserts one string: the triggers at the open, at the write and at View, the page state and one value after
//   View, View and Edit enabled, and the rows and triggers of a First/Next walk.
// Result: as each expected string says: the page stays on its row, is not editable and reads it again.
// Measured on BC 28.5, the two user-name tests on BC 29.0.
// Not measured: Editable() before the expression control is read; the user name itself after View (the control is on the
//   page and is not read).
// BC versions: 27, 28, 29

codeunit 86421 "RV List View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RN Log";

    local procedure Init()
    var
        Line: Record "RV Line";
        FLine: Record "RV FLine";
    begin
        Line.DeleteAll();
        Line."Line No." := 10000;
        Line.Description := 'a';
        Line.Insert();
        Line."Line No." := 20000;
        Line.Description := 'b';
        Line.Insert();
        FLine.DeleteAll();
        FLine."Line No." := 10000;
        FLine.Description := 'a';
        FLine.Insert();
        FLine."Line No." := 20000;
        FLine.Description := 'b';
        FLine.Insert();
        Log.Take();
    end;

    local procedure Taken(): Text
    begin
        exit('[' + Log.Take() + ']');
    end;

    local procedure ChangeStored(No: Integer)
    var
        Line: Record "RV Line";
    begin
        Line.Get(No);
        Line.Description := 'z';
        Line.Modify();
    end;

    local procedure ChangeFlow()
    var
        Line: Record "RV Line";
        FLine: Record "RV FLine";
    begin
        Line.Get(10000);
        Line.Delete();
        FLine.Get(10000);
        FLine.Description := 'z';
        FLine.Modify();
    end;

    local procedure ChangeSameDescription()
    var
        Line: Record "RV Line";
    begin
        // A Modify that keeps the row in both filters.
        Line.Get(20000);
        Line.Modify();
    end;

    local procedure Agr(Write: Boolean): Text
    var
        P: TestPage "RV Agr Lines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeStored(10000);
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

    local procedure Ext(Write: Boolean): Text
    var
        P: TestPage "RV Ext Lines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeStored(10000);
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

    local procedure Sub(Write: Boolean): Text
    var
        P: TestPage "RV Sub Lines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeStored(10000);
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

    local procedure Expr(Write: Boolean): Text
    var
        P: TestPage "RV Expr Lines";
        R: Text;
        Shown: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeStored(10000);
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken();
        Shown := P.Shown.Value;
        R += ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + Shown;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

    local procedure Plain(Write: Boolean): Text
    var
        P: TestPage "RV Plain Lines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeStored(10000);
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

    local procedure PlainFlow(Write: Boolean): Text
    var
        P: TestPage "RV Plain FLines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeFlow();
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Lines.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

    local procedure ProbeFlow(Write: Boolean): Text
    var
        P: TestPage "RV FLines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeFlow();
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Lines.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

    // How: 0 no write, 1 a write to the current row, 2 a write that takes the current row out of the filter.
    local procedure Filtered(ByDescription: Boolean; How: Integer): Text
    var
        P: TestPage "RV Lines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        if ByDescription then
            P.Filter.SetFilter(Description, 'b')
        else
            P.Filter.SetFilter("Line No.", '20000..');
        P.First();
        R := 'open=' + Taken();
        case How of
            1:
                ChangeSameDescription();
            2:
                ChangeStored(20000);
        end;
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' opens=' + P.Opens.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        N := 0;
        if P.First() then begin
            N := 1;
            while P.Next() do
                N += 1;
        end;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;

#if BC29PLUS
    local procedure UserName(Write: Boolean): Text
    var
        P: TestPage "RV User Lines";
        R: Text;
        N: Integer;
    begin
        Init();
        P.OpenEdit();
        P.First();
        R := 'open=' + Taken();
        if Write then
            ChangeStored(10000);
        R += ' write=' + Taken();
        P.View().Invoke();
        R += ' view=' + Taken() + ' editable=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
        R += ' opens=' + P.Opens.Value;
        R += ' viewEnabled=' + Format(P.View().Enabled()) + ' editEnabled=' + Format(P.Edit().Enabled());
        R += ' after=' + Taken();
        P.First();
        N := 1;
        while P.Next() do
            N += 1;
        R += ' n=' + Format(N) + ' walk=' + Taken();
        exit(R);
    end;
#endif

    local procedure Check(Want: Text; Got: Text)
    begin
        Assert.AreEqual(Want, Got, 'observed on real BC');
    end;

    [Test]
    procedure Agr_View()
    begin
        Check('open=[agr(10000) agr(20000) agr(10000)] write=[] view=[agr(10000)] editable=No no=10000 d=a viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Agr(false));
    end;

    [Test]
    procedure Agr_Write_View()
    begin
        Check('open=[agr(10000) agr(20000) agr(10000)] write=[] view=[agr(10000)] editable=No no=10000 d=z viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Agr(true));
    end;

    [Test]
    procedure Ext_View()
    begin
        Check('open=[ext agr ext agr ext agr] write=[] view=[ext agr] editable=No no=10000 d=a viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Ext(false));
    end;

    [Test]
    procedure Ext_Write_View()
    begin
        Check('open=[ext agr ext agr ext agr] write=[] view=[ext agr] editable=No no=10000 d=z viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Ext(true));
    end;

    [Test]
    procedure Sub_View()
    begin
        Check('open=[sub open] write=[] view=[] editable=No no=10000 d=a viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Sub(false));
    end;

    [Test]
    procedure Sub_Write_View()
    begin
        Check('open=[sub open] write=[] view=[] editable=No no=10000 d=z viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Sub(true));
    end;

    [Test]
    procedure Expr_View()
    begin
        Check('open=[] write=[] view=[] editable=No no=10000 d=a viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Expr(false));
    end;

    [Test]
    procedure Expr_Write_View()
    begin
        Check('open=[] write=[] view=[] editable=No no=10000 d=z viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Expr(true));
    end;

    [Test]
    procedure Plain_Write_View()
    begin
        Check('open=[] write=[] view=[] editable=No no=10000 d=z viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', Plain(true));
    end;

    [Test]
    procedure PlainFlow_View()
    begin
        Check('open=[] write=[] view=[] editable=No no=10000 d=1 viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', PlainFlow(false));
    end;

    [Test]
    procedure PlainFlow_Write_View()
    begin
        Check('open=[] write=[] view=[] editable=No no=10000 d=0 viewEnabled=No editEnabled=Yes after=[] n=2 walk=[]', PlainFlow(true));
    end;

    [Test]
    procedure ProbeFlow_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] write=[] view=[agr(10000) agcr(10000)] editable=No no=10000 d=1 viewEnabled=No editEnabled=Yes after=[] n=2 walk=[agr(20000) agr(20000) agcr(20000)]', ProbeFlow(false));
    end;

    [Test]
    procedure ProbeFlow_Write_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] write=[] view=[agr(10000) agcr(10000)] editable=No no=10000 d=0 viewEnabled=No editEnabled=Yes after=[] n=2 walk=[agr(20000) agr(20000) agcr(20000)]', ProbeFlow(true));
    end;

    [Test]
    procedure FilterNo_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) agr(20000) agr(20000) agcr(20000)] write=[] view=[agr(20000) agcr(20000)] editable=No no=20000 d=b opens=1 viewEnabled=No editEnabled=Yes after=[] n=1 walk=[]', Filtered(false, 0));
    end;

    [Test]
    procedure FilterNo_Write_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) agr(20000) agr(20000) agcr(20000)] write=[] view=[agr(20000) agcr(20000)] editable=No no=20000 d=b opens=1 viewEnabled=No editEnabled=Yes after=[] n=1 walk=[]', Filtered(false, 1));
    end;

    [Test]
    procedure FilterDesc_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) agr(20000) agr(20000) agcr(20000)] write=[] view=[agr(20000) agcr(20000)] editable=No no=20000 d=b opens=1 viewEnabled=No editEnabled=Yes after=[] n=1 walk=[]', Filtered(true, 0));
    end;

    [Test]
    procedure FilterDesc_Leave_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000) agr(20000) agr(20000) agcr(20000)] write=[] view=[] editable=No no= d= opens= viewEnabled=No editEnabled=Yes after=[] n=0 walk=[]', Filtered(true, 2));
    end;

#if BC29PLUS
    [Test]
    procedure User_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] write=[] view=[agr(10000) agcr(10000)] editable=No no=10000 d=a opens=1 viewEnabled=No editEnabled=Yes after=[] n=2 walk=[agr(20000) agr(20000) agcr(20000)]', UserName(false));
    end;

    [Test]
    procedure User_Write_View()
    begin
        Check('open=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] write=[] view=[agr(10000) agcr(10000)] editable=No no=10000 d=z opens=1 viewEnabled=No editEnabled=Yes after=[] n=2 walk=[agr(20000) agr(20000) agcr(20000)]', UserName(true));
    end;
#endif
}
