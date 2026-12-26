// Shapes of a page variable page that shows no row when it is closed (al-runner issues 10579, 11480).
page 72668 "LT NR S WP"
{
    PageType = Worksheet;
    SourceTable = "LT NR Lookup Line";
    

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72669 "LT NR S LT"
{
    PageType = List;
    SourceTable = "LT NR Lookup Line";
    SourceTableTemporary = true;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72727 "LT NR S CA"
{
    PageType = Card;
    SourceTable = "LT NR Lookup Line";
    

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72728 "LT NR S CE"
{
    PageType = Card;
    SourceTable = "LT NR Lookup Line";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72731 "LT NR S DO"
{
    PageType = Document;
    SourceTable = "LT NR Lookup Line";
    

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72732 "LT NR S PL"
{
    PageType = ListPlus;
    SourceTable = "LT NR Lookup Line";
    

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72733 "LT NR S SD"
{
    PageType = StandardDialog;
    SourceTable = "LT NR Lookup Line";
    

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72737 "LT NR S LPA"
{
    PageType = ListPart;
    SourceTable = "LT NR Lookup Line";
    

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72738 "LT NR S NP"
{
    PageType = NavigatePage;
    SourceTable = "LT NR Lookup Line";
    

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }

    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;

}
page 72739 "LT NR S WB"
{
    PageType = Worksheet;
    SourceTable = "LT NR Lookup Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 72742 "LT NR S LB"
{
    PageType = List;
    SourceTable = "LT NR Lookup Line";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No") { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
            }
        }
    }
    procedure Sel(var Line: Record "LT NR Lookup Line")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
codeunit 72656 "LT NR Shape Tests"
{
    Subtype = Test;

    var
        How: Text;
        Obs: Text;

    local procedure Note(Name: Text; Value: Text)
    begin
        Obs += Name + '=' + Value + ';';
    end;

    local procedure Dest(Name: Text; var SelLine: Record "LT NR Lookup Line")
    begin
        Note(Name, Format(SelLine.Count()) + ' {' + SelLine.GetFilters() + '} m=' + Format(SelLine.MarkedOnly()));
    end;

    local procedure Row(No: Code[10]; Grp: Code[10])
    var
        Line: Record "LT NR Lookup Line";
    begin
        Line."No" := No;
        Line.Grp := Grp;
        Line.Insert();
    end;

    [ModalPageHandler]
    procedure HWP(var P: TestPage "LT NR S WP")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHWP(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHWP(var P: TestPage "LT NR S WP")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HLT(var P: TestPage "LT NR S LT")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHLT(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHLT(var P: TestPage "LT NR S LT")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HCA(var P: TestPage "LT NR S CA")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHCA(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHCA(var P: TestPage "LT NR S CA")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HCE(var P: TestPage "LT NR S CE")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHCE(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHCE(var P: TestPage "LT NR S CE")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HDO(var P: TestPage "LT NR S DO")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHDO(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHDO(var P: TestPage "LT NR S DO")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HPL(var P: TestPage "LT NR S PL")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHPL(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHPL(var P: TestPage "LT NR S PL")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HSD(var P: TestPage "LT NR S SD")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHSD(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHSD(var P: TestPage "LT NR S SD")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HLPA(var P: TestPage "LT NR S LPA")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHLPA(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHLPA(var P: TestPage "LT NR S LPA")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HNP(var P: TestPage "LT NR S NP")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHNP(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHNP(var P: TestPage "LT NR S NP")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HWB(var P: TestPage "LT NR S WB")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHWB(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHWB(var P: TestPage "LT NR S WB")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HLB(var P: TestPage "LT NR S LB")
    begin
        Note('first', Format(P.First()));
        if How = 'P' then
            exit;
        if TryHLB(P) then
            Note('invoke', 'ok')
        else
            Note('invoke', GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryHLB(var P: TestPage "LT NR S LB")
    begin
        if How = 'O' then
            P.OK().Invoke()
        else
            P.Cancel().Invoke();
    end;

    // CLAIM: page variable closed on no row, cell WP_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HWP')]
    procedure Shape_WP_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S WP";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LT_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLT')]
    procedure Shape_LT_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LT";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell CA_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HCA')]
    procedure Shape_CA_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S CA";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell CE_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HCE')]
    procedure Shape_CE_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S CE";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell DO_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HDO')]
    procedure Shape_DO_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S DO";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell PL_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HPL')]
    procedure Shape_PL_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S PL";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell SD_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HSD')]
    procedure Shape_SD_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S SD";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LPA_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLPA')]
    procedure Shape_LPA_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LPA";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound;result=OK;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell NP_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HNP')]
    procedure Shape_NP_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S NP";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound;result=OK;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell WB_NoLookup_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HWB')]
    procedure Shape_WB_NoLookup_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S WB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound;result=OK;sel=0 {No: ''''} m=No;pos=[,];');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_NoLookup_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_NoLookup_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound;result=OK;sel=0 {No: ''''} m=No;pos=[,];');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell CA_NoLookup_C: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HCA')]
    procedure Shape_CA_NoLookup_C()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S CA";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=TestActionNotFound;result=OK;sel=0 {No: ''''} m=No;pos=[,];');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_PostSetStored: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_PostSetStored()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Row('B1', 'B');
        Row('B2', 'B');
        Line.Get('B2');
        Pg.SetRecord(Line);
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');
        SelLine.MarkedOnly(true);
        Dest('marked', SelLine);

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=1 {No: B2} m=No;pos=[,];marked=0 {Marked: Yes, No: B2} m=Yes;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell WB_PostSetUnstored: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HWB')]
    procedure Shape_WB_PostSetUnstored()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S WB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Line."No" := 'B9';
        Pg.SetRecord(Line);
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');
        SelLine.MarkedOnly(true);
        Dest('marked', SelLine);
        Row('B9', 'B');
        Dest('inserted', SelLine);

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: B9} m=No;pos=[,];marked=0 {Marked: Yes, No: B9} m=Yes;inserted=0 {Marked: Yes, No: B9} m=Yes;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell CA_PostSetDstFilled: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HCA')]
    procedure Shape_CA_PostSetDstFilled()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S CA";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        SelLine."No" := 'X';
        SelLine.Grp := 'Z';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Row('B1', 'B');
        Row('B2', 'B');
        Line.Get('B2');
        Pg.SetRecord(Line);
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=1 {No: B2} m=No;pos=[X,Z];');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_PostSetDstFiltered: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_PostSetDstFiltered()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        SelLine.SetRange(Grp, 'Z');
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Row('B1', 'B');
        Row('B2', 'B');
        Line.Get('B2');
        Pg.SetRecord(Line);
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=1 {No: B2} m=No;pos=[,];');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_PostSetThenView: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_PostSetThenView()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Row('B1', 'B');
        Row('B2', 'B');
        Line.Get('B2');
        Pg.SetRecord(Line);
        Line2.SetRange(Grp, 'Z');
        Pg.SetTableView(Line2);
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=1 {No: B2} m=No;pos=[,];');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell WB_PostViewThenSet: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HWB')]
    procedure Shape_WB_PostViewThenSet()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Line2: Record "LT NR Lookup Line";
        Pg: Page "LT NR S WB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Row('B1', 'B');
        Row('B2', 'B');
        Line.Get('B2');
        Line2.SetRange(Grp, 'B');
        Pg.SetTableView(Line2);
        Pg.SetRecord(Line);
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');

        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=1 {No: B2} m=No;pos=[,];');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_DOther: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_DOther()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        SelLine.SetRange(Grp, 'Z');
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');
        Row('', 'Y');
        Row('X', 'Z');
        Dest('rows', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;pos=[,];rows=1 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_DKeyOther: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_DKeyOther()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        SelLine.SetRange("No", 'X');
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');
        Row('', 'Y');
        Row('X', 'Z');
        Dest('rows', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;pos=[,];rows=1 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell WB_DGroup: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HWB')]
    procedure Shape_WB_DGroup()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S WB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        SelLine.FilterGroup(2);
        SelLine.SetRange(Grp, 'Z');
        SelLine.FilterGroup(0);
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');
        Row('', 'Y');
        Row('X', 'Z');
        Dest('rows', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;pos=[,];rows=1 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_DMarked: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_DMarked()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        SelLine.MarkedOnly(true);
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');
        Row('', 'Y');
        Row('X', 'Z');
        Dest('rows', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {Marked: Yes, No: ''''} m=Yes;pos=[,];rows=0 {Marked: Yes, No: ''''} m=Yes;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell WB_DPos: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HWB')]
    procedure Shape_WB_DPos()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S WB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        SelLine."No" := 'X';
        SelLine.Grp := 'Z';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Note('pos', '[' + SelLine."No" + ',' + SelLine.Grp + ']');
        Row('', 'Y');
        Row('X', 'Z');
        Dest('rows', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;pos=[X,Z];rows=1 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell LB_Twice: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HLB')]
    procedure Shape_LB_Twice()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S LB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Pg.Sel(SelLine);
        Dest('sel2', SelLine);
        Row('', 'Z');
        Row('B1', 'B');
        Dest('rows', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;sel2=0 {No: ''''} m=No;rows=1 {No: ''''} m=No;');
        Observer.Verify();
    end;

    // CLAIM: page variable closed on no row, cell WB_SetView: what SetSelectionFilter gives on the variable afterwards.
    [Test]
    [HandlerFunctions('HWB')]
    procedure Shape_WB_SetView()
    var
        SelLine: Record "LT NR Lookup Line";
        Line: Record "LT NR Lookup Line";
        Pg: Page "LT NR S WB";
        Result: Action;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Discard();
        Line.DeleteAll();
        Obs := '';
        How := 'C';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Note('result', Format(Result));
        Row('B1', 'B');
        Line.SetRange(Grp, 'B');
        Pg.SetTableView(Line);
        Pg.Sel(SelLine);
        Dest('sel', SelLine);
        Observer.Observe('cell', Obs);
        Observer.Expect('cell', 'first=No;invoke=ok;result=LookupCancel;sel=0 {No: ''''} m=No;');
        Observer.Verify();
    end;
}
