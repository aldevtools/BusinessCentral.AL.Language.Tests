// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own log, table and pages below
// Probe: al-runner issue 12427: the built-in View and Edit actions on a Card and a List run with RunModal, with and without
//   LookupMode, while the row is unchanged, changed, deleted or out of the filter. Edit cells invoke View first, then write.
//   Each test asserts one string: the triggers in the handler, the page state, the RunModal result, the GetRecord row and
//   the triggers at the close.
// Result: a modal card reads its row again and closes when the row is gone. A modal list moves to the next row. A list in
//   LookupMode shows Editable = No from the start and View does nothing.
// Measured on BC 28.5.
// Not measured: LookupMode list Edit with a changed row or a row out of the filter; a handler that invokes OK or Cancel after
//   View; a card with a part in a modal.
// BC versions: 27, 28, 29

codeunit 99978 "RVQ Modal Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        State: Text;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() R: Text
    begin
        R := '[' + Entries + ']';
        Entries := '';
    end;

    procedure SetState(S: Text)
    begin
        State := S;
    end;

    procedure GetState(): Text
    begin
        exit(State);
    end;
}

table 99867 "RVQ C"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

page 99904 "RVQ C Card"
{
    PageType = Card;
    SourceTable = "RVQ C";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Modal Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('query(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

page 99905 "RVQ C List"
{
    PageType = List;
    SourceTable = "RVQ C";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(Rows) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } } }

    var
        Log: Codeunit "RVQ Modal Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('query(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

codeunit 99975 "RVQ Modal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ Modal Log";
        Seen: Text;
        DoEdit: Boolean;

    local procedure Change()
    var
        C: Record "RVQ C";
    begin
        case Log.GetState() of
            'changed':
                begin
                    C.Get(10000);
                    C.Description := 'b';
                    C.Modify();
                end;
            'deleted':
                begin
                    C.Get(10000);
                    C.Delete();
                end;
            'outofview':
                begin
                    C.Get(10000);
                    C.Description := 'z';
                    C.Modify();
                end;
        end;
    end;

    [TryFunction]
    local procedure ReadCard(var P: TestPage "RVQ C Card"; var R: Text)
    begin
        R := 'ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
    end;

    [TryFunction]
    local procedure ReadList(var P: TestPage "RVQ C List"; var R: Text)
    begin
        R := 'ed=' + Format(P.Editable()) + ' no=' + P."Line No.".Value + ' d=' + P.Description.Value;
    end;

    [ModalPageHandler]
    procedure CardHandler(var P: TestPage "RVQ C Card")
    var
        R: Text;
    begin
        Seen += 'in=' + Log.Take();
        if DoEdit then begin
            P.View().Invoke();
            Seen += ' first=' + Log.Take();
            Change();
            P.Edit().Invoke();
        end else begin
            Change();
            P.View().Invoke();
        end;
        Seen += ' act=' + Log.Take();
        if ReadCard(P, R) then
            Seen += ' page=' + R
        else
            Seen += ' page=ERR(' + GetLastErrorText() + ')';
        Seen += ' read=' + Log.Take();
    end;

    [ModalPageHandler]
    procedure ListHandler(var P: TestPage "RVQ C List")
    var
        R: Text;
    begin
        Seen += 'in=' + Log.Take();
        if DoEdit then begin
            P.View().Invoke();
            Seen += ' first=' + Log.Take();
            Change();
            P.Edit().Invoke();
        end else begin
            Change();
            P.View().Invoke();
        end;
        Seen += ' act=' + Log.Take();
        if ReadList(P, R) then
            Seen += ' page=' + R
        else
            Seen += ' page=ERR(' + GetLastErrorText() + ')';
        Seen += ' read=' + Log.Take();
    end;

    local procedure Init()
    var
        C: Record "RVQ C";
    begin
        C.DeleteAll();
        C."Line No." := 10000;
        C.Description := 'a';
        C.Insert();
        C."Line No." := 20000;
        C.Description := 'b';
        C.Insert();
        Commit();
        Log.Take();
        Seen := '';
    end;

    local procedure RunCard(State: Text; Lookup: Boolean; Edit: Boolean): Text
    var
        C: Record "RVQ C";
        Got: Record "RVQ C";
        Pg: Page "RVQ C Card";
        Result: Action;
    begin
        Init();
        Log.SetState(State);
        DoEdit := Edit;
        C.SetFilter(Description, 'a|b');
        C.FindFirst();
        Pg.SetTableView(C);
        Pg.SetRecord(C);
        Pg.LookupMode(Lookup);
        Result := Pg.RunModal();
        Pg.GetRecord(Got);
        exit(StrSubstNo('%1 result=%2 got=%3/%4 end=%5', Seen, Result, Got."Line No.", Got.Description, Log.Take()));
    end;

    local procedure RunList(State: Text; Lookup: Boolean; Edit: Boolean): Text
    var
        C: Record "RVQ C";
        Got: Record "RVQ C";
        Pg: Page "RVQ C List";
        Result: Action;
    begin
        Init();
        Log.SetState(State);
        DoEdit := Edit;
        C.SetFilter(Description, 'a|b');
        C.FindFirst();
        Pg.SetTableView(C);
        Pg.SetRecord(C);
        Pg.LookupMode(Lookup);
        Result := Pg.RunModal();
        Pg.GetRecord(Got);
        exit(StrSubstNo('%1 result=%2 got=%3/%4 end=%5', Seen, Result, Got."Line No.", Got.Description, Log.Take()));
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_View_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=No no=10000 d=a read=[] result=OK got=10000/a end=[query(OK) close]', RunCard('same', false, false), 'C_Card_View_Same');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_View_Changed()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=No no=10000 d=b read=[] result=OK got=10000/b end=[query(OK) close]', RunCard('changed', false, false), 'C_Card_View_Changed');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_View_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[query(OK) close] page=ERR(The TestPage is not open.) read=[] result=OK got=10000/a end=[]', RunCard('deleted', false, false), 'C_Card_View_Deleted');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_View_OutOfView()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[query(OK) close] page=ERR(The TestPage is not open.) read=[] result=OK got=10000/a end=[]', RunCard('outofview', false, false), 'C_Card_View_OutOfView');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_View_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=No no=10000 d=a read=[] result=LookupCancel got=10000/a end=[query(LookupCancel) close]', RunCard('same', true, false), 'C_CardLookup_View_Same');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_View_Changed()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=No no=10000 d=b read=[] result=LookupCancel got=10000/b end=[query(LookupCancel) close]', RunCard('changed', true, false), 'C_CardLookup_View_Changed');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_View_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[query(LookupCancel) close] page=ERR(The TestPage is not open.) read=[] result=LookupCancel got=10000/a end=[]', RunCard('deleted', true, false), 'C_CardLookup_View_Deleted');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_View_OutOfView()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] act=[query(LookupCancel) close] page=ERR(The TestPage is not open.) read=[] result=LookupCancel got=10000/a end=[]', RunCard('outofview', true, false), 'C_CardLookup_View_OutOfView');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_Edit_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=Yes no=10000 d=a read=[] result=OK got=10000/a end=[query(OK) close]', RunCard('same', false, true), 'C_Card_Edit_Same');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_Edit_Changed()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=Yes no=10000 d=b read=[] result=OK got=10000/b end=[query(OK) close]', RunCard('changed', false, true), 'C_Card_Edit_Changed');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_Edit_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[query(OK) close] page=ERR(The TestPage is not open.) read=[] result=OK got=10000/a end=[]', RunCard('deleted', false, true), 'C_Card_Edit_Deleted');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_Card_Edit_OutOfView()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[query(OK) close] page=ERR(The TestPage is not open.) read=[] result=OK got=10000/a end=[]', RunCard('outofview', false, true), 'C_Card_Edit_OutOfView');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_Edit_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=Yes no=10000 d=a read=[] result=LookupCancel got=10000/a end=[query(LookupCancel) close]', RunCard('same', true, true), 'C_CardLookup_Edit_Same');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_Edit_Changed()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=Yes no=10000 d=b read=[] result=LookupCancel got=10000/b end=[query(LookupCancel) close]', RunCard('changed', true, true), 'C_CardLookup_Edit_Changed');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_Edit_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[query(LookupCancel) close] page=ERR(The TestPage is not open.) read=[] result=LookupCancel got=10000/a end=[]', RunCard('deleted', true, true), 'C_CardLookup_Edit_Deleted');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure C_CardLookup_Edit_OutOfView()
    begin
        Assert.AreEqual('in=[open agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[query(LookupCancel) close] page=ERR(The TestPage is not open.) read=[] result=LookupCancel got=10000/a end=[]', RunCard('outofview', true, true), 'C_CardLookup_Edit_OutOfView');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_View_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=No no=10000 d=a read=[] result=OK got=10000/a end=[query(OK) close]', RunList('same', false, false), 'C_List_View_Same');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_View_Changed()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=No no=10000 d=b read=[] result=OK got=10000/b end=[query(OK) close]', RunList('changed', false, false), 'C_List_View_Changed');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_View_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[agr(20000) agr(20000) agcr(20000)] page=ed=No no=20000 d=b read=[] result=OK got=20000/b end=[query(OK) close]', RunList('deleted', false, false), 'C_List_View_Deleted');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_View_OutOfView()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[agr(20000) agr(20000) agcr(20000)] page=ed=No no=20000 d=b read=[] result=OK got=20000/b end=[query(OK) close]', RunList('outofview', false, false), 'C_List_View_OutOfView');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_ListLookup_View_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[] page=ed=No no=10000 d=a read=[] result=LookupCancel got=10000/a end=[query(LookupCancel) close]', RunList('same', true, false), 'C_ListLookup_View_Same');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_ListLookup_View_Changed()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[] page=ed=No no=10000 d=a read=[] result=LookupCancel got=10000/a end=[query(LookupCancel) close]', RunList('changed', true, false), 'C_ListLookup_View_Changed');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_ListLookup_View_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[] page=ed=No no=10000 d=a read=[] result=LookupCancel got=10000/a end=[query(LookupCancel) close]', RunList('deleted', true, false), 'C_ListLookup_View_Deleted');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_ListLookup_View_OutOfView()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] act=[] page=ed=No no=10000 d=a read=[] result=LookupCancel got=10000/a end=[query(LookupCancel) close]', RunList('outofview', true, false), 'C_ListLookup_View_OutOfView');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_Edit_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=Yes no=10000 d=a read=[] result=OK got=10000/a end=[query(OK) close]', RunList('same', false, true), 'C_List_Edit_Same');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_Edit_Changed()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(10000) agcr(10000)] page=ed=Yes no=10000 d=b read=[] result=OK got=10000/b end=[query(OK) close]', RunList('changed', false, true), 'C_List_Edit_Changed');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_Edit_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(20000) agr(20000) agcr(20000)] page=ed=Yes no=20000 d=b read=[] result=OK got=20000/b end=[query(OK) close]', RunList('deleted', false, true), 'C_List_Edit_Deleted');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_List_Edit_OutOfView()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] first=[agr(10000) agcr(10000)] act=[agr(20000) agr(20000) agcr(20000)] page=ed=Yes no=20000 d=b read=[] result=OK got=20000/b end=[query(OK) close]', RunList('outofview', false, true), 'C_List_Edit_OutOfView');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_ListLookup_Edit_Same()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] first=[] act=[agr(10000) agcr(10000)] page=ed=Yes no=10000 d=a read=[] result=LookupCancel got=10000/a end=[query(LookupCancel) close]', RunList('same', true, true), 'C_ListLookup_Edit_Same');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure C_ListLookup_Edit_Deleted()
    begin
        Assert.AreEqual('in=[open agr(10000) agr(20000) agr(10000) agr(10000) agcr(10000)] first=[] act=[agr(20000) agr(20000) agcr(20000)] page=ed=Yes no=20000 d=b read=[] result=LookupCancel got=20000/b end=[query(LookupCancel) close]', RunList('deleted', true, true), 'C_ListLookup_Edit_Deleted');
    end;
}
