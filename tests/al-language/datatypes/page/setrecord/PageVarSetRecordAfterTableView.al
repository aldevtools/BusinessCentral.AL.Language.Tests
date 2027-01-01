// Facts: a Page variable that has not run yet is given SetTableView and SetRecord; what the page's own procedures then
// read in Rec (values, filters of groups 0, 2 and 4, xRec), what GetRecord and SetSelectionFilter give, and what the run reads.
table 99682 "LT PVS Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Grp; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 99683 "LT PVS Log"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Reset()
    begin
        T := '';
    end;

    procedure Add(S: Text)
    begin
        T += S + '; ';
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;
}

page 99682 "LT PVS Card"
{
    PageType = Card;
    SourceTable = "LT PVS Row";

    layout
    {
        area(Content)
        {
            group(R) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open ' + Describe());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('acr ' + Rec."No.");
    end;

    procedure Describe(): Text
    var
        G0: Text;
        G2: Text;
        G4: Text;
    begin
        G0 := Rec.GetFilters();
        Rec.FilterGroup(2);
        G2 := Rec.GetFilters();
        Rec.FilterGroup(4);
        G4 := Rec.GetFilters();
        Rec.FilterGroup(0);
        exit(StrSubstNo('No=%1 Name=%2 Grp=%3 F0=[%4] F2=[%5] F4=[%6] x=%7/%8', Rec."No.", Rec.Name, Rec.Grp, G0, G2, G4, xRec."No.", xRec.Name));
    end;

    procedure SetName(N: Text[30])
    begin
        Rec.Name := N;
    end;

    procedure AddFilter()
    begin
        Rec.SetRange(Grp, 0, 100);
    end;

    var
        Log: Codeunit "LT PVS Log";
}

page 99683 "LT PVS List"
{
    PageType = List;
    SourceTable = "LT PVS Row";

    layout
    {
        area(Content)
        {
            repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('open ' + Describe());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('acr ' + Rec."No.");
    end;

    procedure Describe(): Text
    var
        G0: Text;
        G2: Text;
    begin
        G0 := Rec.GetFilters();
        Rec.FilterGroup(2);
        G2 := Rec.GetFilters();
        Rec.FilterGroup(0);
        exit(StrSubstNo('No=%1 Name=%2 Grp=%3 F0=[%4] F2=[%5] x=%6/%7', Rec."No.", Rec.Name, Rec.Grp, G0, G2, xRec."No.", xRec.Name));
    end;

    var
        Log: Codeunit "LT PVS Log";
}

pageextension 99682 "LT PVS Card Ext" extends "LT PVS Card"
{
    procedure ExtDescribe(): Text
    begin
        exit('ext ' + Rec."No." + '/' + Rec.Name + ' [' + Rec.GetFilters() + ']');
    end;
}

codeunit 99684 "LT PVS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT PVS Log";
        Row: Record "LT PVS Row";
        F: Record "LT PVS Row";
        Sel: Record "LT PVS Row";

    local procedure Init()
    begin
        Row.Reset();
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Name := 'first';
        Row.Grp := 1;
        Row.Insert();
        Row."No." := 'B';
        Row.Name := 'second';
        Row.Grp := 2;
        Row.Insert();
        Commit();
        Row.Reset();
        Clear(Row);
        F.Reset();
        Clear(F);
        Sel.Reset();
        Clear(Sel);
        Log.Reset();
    end;

    [ModalPageHandler]
    procedure CardH(var P: TestPage "LT PVS Card")
    begin
        Log.Add('h ' + P."No.".Value());
    end;

    [ModalPageHandler]
    procedure ListH(var P: TestPage "LT PVS List")
    begin
        Log.Add('h ' + P."No.".Value());
    end;

    [Test]
    procedure SetRecordOnly()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure SetRecordThenSetTableView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetRecord(Row);
        Card.SetTableView(F);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure SetTableViewThenSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure RecordInsideFilteredView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('A');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=A Name=first Grp=1 F0=[Grp: 1] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure RecordOutsideView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure ViewFilterInGroup2()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.FilterGroup(2);
        F.SetRange(Grp, 1);
        F.FilterGroup(0);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[Grp: 1] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure ViewFilterInGroup4()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.FilterGroup(4);
        F.SetRange(Grp, 1);
        F.FilterGroup(0);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[Grp: 1] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure SetRecordThenFilteredView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetRecord(Row);
        Card.SetTableView(F);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure ChangedRecordAfterView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Row.Name := 'changed';
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=changed Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure UnsavedRecordAfterView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row."No." := 'Z';
        Row.Name := 'unsaved';
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=Z Name=unsaved Grp=0 F0=[Grp: 1] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure SecondSetRecordWins()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Row.Get('A');
        Card.SetRecord(Row);
        Assert.AreEqual('No=A Name=first Grp=1 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure SecondViewKeepsRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        F.SetRange(Grp, 2);
        Card.SetTableView(F);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[Grp: 2] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure SetRecordViewSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetRecord(Row);
        Card.SetTableView(F);
        Row.Get('A');
        Card.SetRecord(Row);
        Assert.AreEqual('No=A Name=first Grp=1 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure RecordFiltersNotTaken()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Row.SetRange(Name, 'second');
        F.SetRange(Grp, 1);
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure SelectionFilterAfterSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Card.SetSelectionFilter(Sel);
        Assert.AreEqual('sel=[No.: B] No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/', 'sel=[' + Sel.GetFilters() + '] ' + Card.Describe(), '');
    end;

    [Test]
    procedure SelectionFilterBeforeSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetSelectionFilter(Sel);
        Card.SetRecord(Row);
        Assert.AreEqual('sel=[No.: ''''] No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', 'sel=[' + Sel.GetFilters() + '] ' + Card.Describe(), '');
    end;

    [Test]
    procedure SelectionFilterSetRecordOnly()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetRecord(Row);
        Card.SetSelectionFilter(Sel);
        Assert.AreEqual('sel=[No.: B] No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', 'sel=[' + Sel.GetFilters() + '] ' + Card.Describe(), '');
    end;

    [Test]
    procedure PageExtensionReadsRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('ext B/second [Grp: 1]', Card.ExtDescribe(), '');
    end;

    [Test]
    procedure LookupModeAfterSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Card.LookupMode(true);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure LookupModeBeforeView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.LookupMode(true);
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure ProcedureBeforeView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.Describe();
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure ProcedureBetweenViewAndSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetTableView(F);
        Card.Describe();
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunAfterProcedureReadsRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Card.Describe();
        Log.Reset();
        Card.RunModal();
        Assert.AreEqual('open No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/; acr A; h A; ', Log.Get(), '');
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RecAfterRunModal()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Card.RunModal();
        Assert.AreEqual(
          'open No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/; acr A; h A;  after No=A Name=first Grp=1 F0=[Grp: 1] F2=[] F4=[] x=A/first',
          Log.Get() + ' after ' + Card.Describe(), '');
    end;

    [Test]
    [HandlerFunctions('CardH')]
    procedure RunModalWithRecordInView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1, 2);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Card.RunModal();
        Assert.AreEqual('open No=B Name=second Grp=2 F0=[Grp: 1..2] F2=[] F4=[] x=/; acr B; h B; ', Log.Get(), '');
    end;

    [Test]
    procedure PageProcedureChangesRecAfterSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Card.SetName('byproc');
        Assert.AreEqual('No=B Name=byproc Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure PageFilterSurvivesSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetTableView(F);
        Card.AddFilter();
        Card.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[Grp: 0..100] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure PageProcedureChangesRecBeforeView()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        Row.Get('B');
        Card.SetRecord(Row);
        Card.SetName('byproc');
        Card.SetTableView(F);
        Assert.AreEqual('No=B Name=byproc Grp=2 F0=[] F2=[] F4=[] x=/', Card.Describe(), '');
    end;

    [Test]
    procedure ListRecordOutsideView()
    var
        Lst: Page "LT PVS List";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Lst.SetTableView(F);
        Lst.SetRecord(Row);
        Assert.AreEqual('No=B Name=second Grp=2 F0=[Grp: 1] F2=[] x=/', Lst.Describe(), '');
    end;

    [Test]
    [HandlerFunctions('ListH')]
    procedure ListRunModalAfterSetRecord()
    var
        Lst: Page "LT PVS List";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Lst.SetTableView(F);
        Lst.SetRecord(Row);
        Lst.RunModal();
        Assert.AreEqual(
          'open No=B Name=second Grp=2 F0=[Grp: 1] F2=[] x=/; acr A; h A;  after No=A Name=first Grp=1 F0=[Grp: 1] F2=[] x=A/first',
          Log.Get() + ' after ' + Lst.Describe(), '');
    end;

    [Test]
    procedure GetRecordAfterViewAndSetRecord()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Card.GetRecord(Sel);
        Assert.AreEqual(
          'get=B [] No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/',
          'get=' + Sel."No." + ' [' + Sel.GetFilters() + '] ' + Card.Describe(), '');
    end;

    [Test]
    procedure LaterChangeOfRecordNotSeen()
    var
        Card: Page "LT PVS Card";
    begin
        Init();
        F.SetRange(Grp, 1);
        Row.Get('B');
        Card.SetTableView(F);
        Card.SetRecord(Row);
        Row.Name := 'later';
        Assert.AreEqual('No=B Name=second Grp=2 F0=[Grp: 1] F2=[] F4=[] x=/', Card.Describe(), '');
    end;
}
