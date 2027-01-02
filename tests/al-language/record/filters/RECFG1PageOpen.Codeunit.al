// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10646 (runner pull request 11262, review round 6).
// Area: a page as it opens under a group 1 filter (Flag = true). The value: the row in OnOpenPage with the filters of group 0
//   and group 1 of Rec, for ListF and CardF the first OnFindRecord call, and the row the modal handler sees.
//   Table "REC FG1 G1 Row" (declared in RECFG1SetChanges.Codeunit.al), rows 1 to 5: Flag = even, Tag = 6 - Id, Dec = Id,
//   Name = 'N' + Id. Every filter named below is set in filter group 1 by another variable of the table.
// Test names: page (List, Card; ListF, CardF have OnFindRecord) _ route _ filter.
//   Route: None (Page variable, RunModal); Run1, Run3, Run4 (Page.RunModal with row 1, 3, 4); Set3, Set4 (SetRecord);
//   View (SetTableView); View3 (SetTableView of Id 1..5 and SetRecord of row 3).
//   Filter: Live (set), Back (set, removed after SetTableView/SetRecord, before the open), Never.
// BC versions: 28.5 (measured with a standalone app, two equal runs); 27.5 and 29.0 by the corpus CI

codeunit 63320 "REC FG1 PO Set"
{
    SingleInstance = true;

    var
        Seen: Text;
        Calls: Integer;

    procedure Reset()
    var
        R: Record "REC FG1 G1 Row";
        I: Integer;
    begin
        Act('clear');
        R.Reset();
        R.DeleteAll();
        for I := 1 to 5 do begin
            R.Init();
            R.Id := I;
            R.Flag := I mod 2 = 0;
            R.Tag := 6 - I;
            R.Dec := I;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
        Seen := '';
        Calls := 0;
        Commit();
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure First(): Boolean
    begin
        Calls += 1;
        exit(Calls = 1);
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Act(What: Text)
    var
        R: Record "REC FG1 G1 Row";
    begin
        R.FilterGroup(1);
        case What of
            'clear':
                begin
                    R.SetRange(Flag);
                    R.SetRange(Tag);
                    R.SetRange(Dec);
                    R.SetRange(Name);
                end;
            'flag':
                R.SetRange(Flag, true);
            'unflag':
                R.SetRange(Flag);
            'dec3':
                R.SetRange(Dec, 3);
            'dec13':
                R.SetRange(Dec, 1, 3);
            'dec35':
                R.SetRange(Dec, 3, 5);
            'undec':
                R.SetRange(Dec);
            'name3':
                R.SetRange(Name, 'N3');
            'tag1':
                R.SetRange(Tag, 1);
            'tag3':
                R.SetRange(Tag, 3);
            'tag5':
                R.SetRange(Tag, 5);
        end;
        R.FilterGroup(0);
    end;

    procedure Acts(List: Text)
    var
        Part: Text;
    begin
        foreach Part in List.Split(',') do
            if Part <> '' then
                Act(Part);
    end;
}

page 63306 "REC FG1 PO List"
{
    PageType = List;
    SourceTable = "REC FG1 G1 Row";
    layout { area(Content) { repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('open:' + Format(Rec.Id) + Groups());
    end;

    local procedure Groups(): Text
    var
        T: Text;
    begin
        T := '{0:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(1);
        T += '{1:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(0);
        exit(T);
    end;
}

page 63308 "REC FG1 PO Card"
{
    PageType = Card;
    SourceTable = "REC FG1 G1 Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('open:' + Format(Rec.Id) + Groups());
    end;

    local procedure Groups(): Text
    var
        T: Text;
    begin
        T := '{0:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(1);
        T += '{1:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(0);
        exit(T);
    end;
}

page 63310 "REC FG1 PO ListF"
{
    PageType = List;
    SourceTable = "REC FG1 G1 Row";
    layout { area(Content) { repeater(Rows) { field(Id; Rec.Id) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('open:' + Format(Rec.Id) + Groups());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        S: Codeunit "REC FG1 PO Set";
        Found: Boolean;
    begin
        if S.First() then begin
            S.Add('find[' + Which + ']' + Format(Rec.Id) + Groups());
            Found := Rec.Find(Which);
            S.Add('->' + Format(Found) + ':' + Format(Rec.Id));
            exit(Found);
        end;
        exit(Rec.Find(Which));
    end;

    local procedure Groups(): Text
    var
        T: Text;
    begin
        T := '{0:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(1);
        T += '{1:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(0);
        exit(T);
    end;
}

page 63312 "REC FG1 PO CardF"
{
    PageType = Card;
    SourceTable = "REC FG1 G1 Row";
    layout { area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('open:' + Format(Rec.Id) + Groups());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        S: Codeunit "REC FG1 PO Set";
        Found: Boolean;
    begin
        if S.First() then begin
            S.Add('find[' + Which + ']' + Format(Rec.Id) + Groups());
            Found := Rec.Find(Which);
            S.Add('->' + Format(Found) + ':' + Format(Rec.Id));
            exit(Found);
        end;
        exit(Rec.Find(Which));
    end;

    local procedure Groups(): Text
    var
        T: Text;
    begin
        T := '{0:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(1);
        T += '{1:' + Rec.GetFilters() + '}';
        Rec.FilterGroup(0);
        exit(T);
    end;
}

codeunit 63321 "REC FG1 PO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_None_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.RunModal();
        Observer.Observe('List_None_Live', S.Result());
        Observer.Expect('List_None_Live', 'open:0{0:}{1:Flag: Yes} shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_None_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('List_None_Back', S.Result());
        Observer.Expect('List_None_Back', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_None_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.RunModal();
        Observer.Observe('List_None_Never', S.Result());
        Observer.Expect('List_None_Never', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run1_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run1_Live', S.Result());
        Observer.Expect('List_Run1_Live', 'open:1{0:}{1:Flag: Yes} shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run1_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run1_Back', S.Result());
        Observer.Expect('List_Run1_Back', 'open:1{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run1_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run1_Never', S.Result());
        Observer.Expect('List_Run1_Never', 'open:1{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run3_Live', S.Result());
        Observer.Expect('List_Run3_Live', 'open:3{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run3_Back', S.Result());
        Observer.Expect('List_Run3_Back', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run3_Never', S.Result());
        Observer.Expect('List_Run3_Never', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run4_Live', S.Result());
        Observer.Expect('List_Run4_Live', 'open:4{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run4_Back', S.Result());
        Observer.Expect('List_Run4_Back', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Run4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        Page.RunModal(Page::"REC FG1 PO List", Row);
        Observer.Observe('List_Run4_Never', S.Result());
        Observer.Expect('List_Run4_Never', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Set3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('List_Set3_Live', S.Result());
        Observer.Expect('List_Set3_Live', 'open:3{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Set3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('List_Set3_Back', S.Result());
        Observer.Expect('List_Set3_Back', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Set3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('List_Set3_Never', S.Result());
        Observer.Expect('List_Set3_Never', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Set4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('List_Set4_Live', S.Result());
        Observer.Expect('List_Set4_Live', 'open:4{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Set4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('List_Set4_Back', S.Result());
        Observer.Expect('List_Set4_Back', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_Set4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('List_Set4_Never', S.Result());
        Observer.Expect('List_Set4_Never', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_View_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('List_View_Live', S.Result());
        Observer.Expect('List_View_Live', 'open:0{0:}{1:Flag: Yes} shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_View_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('List_View_Back', S.Result());
        Observer.Expect('List_View_Back', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_View_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('List_View_Never', S.Result());
        Observer.Expect('List_View_Never', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_View3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('List_View3_Live', S.Result());
        Observer.Expect('List_View3_Live', 'open:3{0:Id: 1..5}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_View3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('List_View3_Back', S.Result());
        Observer.Expect('List_View3_Back', 'open:3{0:Id: 1..5}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HList')]
    procedure List_View3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO List";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('List_View3_Never', S.Result());
        Observer.Expect('List_View3_Never', 'open:3{0:Id: 1..5}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_None_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.RunModal();
        Observer.Observe('Card_None_Live', S.Result());
        Observer.Expect('Card_None_Live', 'open:0{0:}{1:Flag: Yes} shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_None_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('Card_None_Back', S.Result());
        Observer.Expect('Card_None_Back', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_None_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.RunModal();
        Observer.Observe('Card_None_Never', S.Result());
        Observer.Expect('Card_None_Never', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run1_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run1_Live', S.Result());
        Observer.Expect('Card_Run1_Live', 'open:1{0:}{1:Flag: Yes} shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run1_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run1_Back', S.Result());
        Observer.Expect('Card_Run1_Back', 'open:1{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run1_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run1_Never', S.Result());
        Observer.Expect('Card_Run1_Never', 'open:1{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run3_Live', S.Result());
        Observer.Expect('Card_Run3_Live', 'open:3{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run3_Back', S.Result());
        Observer.Expect('Card_Run3_Back', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run3_Never', S.Result());
        Observer.Expect('Card_Run3_Never', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run4_Live', S.Result());
        Observer.Expect('Card_Run4_Live', 'open:4{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run4_Back', S.Result());
        Observer.Expect('Card_Run4_Back', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Run4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        Page.RunModal(Page::"REC FG1 PO Card", Row);
        Observer.Observe('Card_Run4_Never', S.Result());
        Observer.Expect('Card_Run4_Never', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Set3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('Card_Set3_Live', S.Result());
        Observer.Expect('Card_Set3_Live', 'open:3{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Set3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('Card_Set3_Back', S.Result());
        Observer.Expect('Card_Set3_Back', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Set3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('Card_Set3_Never', S.Result());
        Observer.Expect('Card_Set3_Never', 'open:3{0:}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Set4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('Card_Set4_Live', S.Result());
        Observer.Expect('Card_Set4_Live', 'open:4{0:}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Set4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('Card_Set4_Back', S.Result());
        Observer.Expect('Card_Set4_Back', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_Set4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('Card_Set4_Never', S.Result());
        Observer.Expect('Card_Set4_Never', 'open:4{0:}{1:} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_View_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('Card_View_Live', S.Result());
        Observer.Expect('Card_View_Live', 'open:0{0:}{1:Flag: Yes} shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_View_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('Card_View_Back', S.Result());
        Observer.Expect('Card_View_Back', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_View_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('Card_View_Never', S.Result());
        Observer.Expect('Card_View_Never', 'open:0{0:}{1:} shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_View3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('Card_View3_Live', S.Result());
        Observer.Expect('Card_View3_Live', 'open:3{0:Id: 1..5}{1:Flag: Yes} shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_View3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('Card_View3_Back', S.Result());
        Observer.Expect('Card_View3_Back', 'open:3{0:Id: 1..5}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCard')]
    procedure Card_View3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO Card";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('Card_View3_Never', S.Result());
        Observer.Expect('Card_View3_Never', 'open:3{0:Id: 1..5}{1:} shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_None_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.RunModal();
        Observer.Observe('ListF_None_Live', S.Result());
        Observer.Expect('ListF_None_Live', 'open:0{0:}{1:Flag: Yes} find[=>]0{0:}{1:Flag: Yes} ->Yes:2 shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_None_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('ListF_None_Back', S.Result());
        Observer.Expect('ListF_None_Back', 'open:0{0:}{1:} find[=>]0{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_None_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.RunModal();
        Observer.Observe('ListF_None_Never', S.Result());
        Observer.Expect('ListF_None_Never', 'open:0{0:}{1:} find[=>]0{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run1_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run1_Live', S.Result());
        Observer.Expect('ListF_Run1_Live', 'open:1{0:}{1:Flag: Yes} find[=>]1{0:}{1:Flag: Yes} ->Yes:2 shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run1_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run1_Back', S.Result());
        Observer.Expect('ListF_Run1_Back', 'open:1{0:}{1:} find[=>]1{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run1_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run1_Never', S.Result());
        Observer.Expect('ListF_Run1_Never', 'open:1{0:}{1:} find[=>]1{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run3_Live', S.Result());
        Observer.Expect('ListF_Run3_Live', 'open:3{0:}{1:Flag: Yes} find[=>]3{0:}{1:Flag: Yes} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run3_Back', S.Result());
        Observer.Expect('ListF_Run3_Back', 'open:3{0:}{1:} find[=>]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run3_Never', S.Result());
        Observer.Expect('ListF_Run3_Never', 'open:3{0:}{1:} find[=>]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run4_Live', S.Result());
        Observer.Expect('ListF_Run4_Live', 'open:4{0:}{1:Flag: Yes} find[=>]4{0:}{1:Flag: Yes} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run4_Back', S.Result());
        Observer.Expect('ListF_Run4_Back', 'open:4{0:}{1:} find[=>]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Run4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        Page.RunModal(Page::"REC FG1 PO ListF", Row);
        Observer.Observe('ListF_Run4_Never', S.Result());
        Observer.Expect('ListF_Run4_Never', 'open:4{0:}{1:} find[=>]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Set3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('ListF_Set3_Live', S.Result());
        Observer.Expect('ListF_Set3_Live', 'open:3{0:}{1:Flag: Yes} find[=>]3{0:}{1:Flag: Yes} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Set3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('ListF_Set3_Back', S.Result());
        Observer.Expect('ListF_Set3_Back', 'open:3{0:}{1:} find[=>]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Set3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('ListF_Set3_Never', S.Result());
        Observer.Expect('ListF_Set3_Never', 'open:3{0:}{1:} find[=>]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Set4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('ListF_Set4_Live', S.Result());
        Observer.Expect('ListF_Set4_Live', 'open:4{0:}{1:Flag: Yes} find[=>]4{0:}{1:Flag: Yes} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Set4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('ListF_Set4_Back', S.Result());
        Observer.Expect('ListF_Set4_Back', 'open:4{0:}{1:} find[=>]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_Set4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('ListF_Set4_Never', S.Result());
        Observer.Expect('ListF_Set4_Never', 'open:4{0:}{1:} find[=>]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_View_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('ListF_View_Live', S.Result());
        Observer.Expect('ListF_View_Live', 'open:0{0:}{1:Flag: Yes} find[=>]0{0:}{1:Flag: Yes} ->Yes:2 shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_View_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('ListF_View_Back', S.Result());
        Observer.Expect('ListF_View_Back', 'open:0{0:}{1:} find[=>]0{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_View_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('ListF_View_Never', S.Result());
        Observer.Expect('ListF_View_Never', 'open:0{0:}{1:} find[=>]0{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_View3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('ListF_View3_Live', S.Result());
        Observer.Expect('ListF_View3_Live', 'open:3{0:Id: 1..5}{1:Flag: Yes} find[=>]3{0:Id: 1..5}{1:Flag: Yes} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_View3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('ListF_View3_Back', S.Result());
        Observer.Expect('ListF_View3_Back', 'open:3{0:Id: 1..5}{1:} find[=>]3{0:Id: 1..5}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HListF')]
    procedure ListF_View3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO ListF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('ListF_View3_Never', S.Result());
        Observer.Expect('ListF_View3_Never', 'open:3{0:Id: 1..5}{1:} find[=>]3{0:Id: 1..5}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_None_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.RunModal();
        Observer.Observe('CardF_None_Live', S.Result());
        Observer.Expect('CardF_None_Live', 'open:0{0:}{1:Flag: Yes} find[=]0{0:}{1:Flag: Yes} ->No:0 shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_None_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('CardF_None_Back', S.Result());
        Observer.Expect('CardF_None_Back', 'open:0{0:}{1:} find[=]0{0:}{1:} ->No:0 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_None_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.RunModal();
        Observer.Observe('CardF_None_Never', S.Result());
        Observer.Expect('CardF_None_Never', 'open:0{0:}{1:} find[=]0{0:}{1:} ->No:0 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run1_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run1_Live', S.Result());
        Observer.Expect('CardF_Run1_Live', 'open:1{0:}{1:Flag: Yes} find[=]1{0:}{1:Flag: Yes} ->No:1 shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run1_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run1_Back', S.Result());
        Observer.Expect('CardF_Run1_Back', 'open:1{0:}{1:} find[=]1{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run1_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(1);
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run1_Never', S.Result());
        Observer.Expect('CardF_Run1_Never', 'open:1{0:}{1:} find[=]1{0:}{1:} ->Yes:1 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run3_Live', S.Result());
        Observer.Expect('CardF_Run3_Live', 'open:3{0:}{1:Flag: Yes} find[=]3{0:}{1:Flag: Yes} ->No:3 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run3_Back', S.Result());
        Observer.Expect('CardF_Run3_Back', 'open:3{0:}{1:} find[=]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run3_Never', S.Result());
        Observer.Expect('CardF_Run3_Never', 'open:3{0:}{1:} find[=]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run4_Live', S.Result());
        Observer.Expect('CardF_Run4_Live', 'open:4{0:}{1:Flag: Yes} find[=]4{0:}{1:Flag: Yes} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        S.Act('unflag');
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run4_Back', S.Result());
        Observer.Expect('CardF_Run4_Back', 'open:4{0:}{1:} find[=]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Run4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        Page.RunModal(Page::"REC FG1 PO CardF", Row);
        Observer.Observe('CardF_Run4_Never', S.Result());
        Observer.Expect('CardF_Run4_Never', 'open:4{0:}{1:} find[=]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Set3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('CardF_Set3_Live', S.Result());
        Observer.Expect('CardF_Set3_Live', 'open:3{0:}{1:Flag: Yes} find[=]3{0:}{1:Flag: Yes} ->No:3 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Set3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('CardF_Set3_Back', S.Result());
        Observer.Expect('CardF_Set3_Back', 'open:3{0:}{1:} find[=]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Set3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('CardF_Set3_Never', S.Result());
        Observer.Expect('CardF_Set3_Never', 'open:3{0:}{1:} find[=]3{0:}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Set4_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('CardF_Set4_Live', S.Result());
        Observer.Expect('CardF_Set4_Live', 'open:4{0:}{1:Flag: Yes} find[=]4{0:}{1:Flag: Yes} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Set4_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        S.Act('flag');
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('CardF_Set4_Back', S.Result());
        Observer.Expect('CardF_Set4_Back', 'open:4{0:}{1:} find[=]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_Set4_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(4);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('CardF_Set4_Never', S.Result());
        Observer.Expect('CardF_Set4_Never', 'open:4{0:}{1:} find[=]4{0:}{1:} ->Yes:4 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_View_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('CardF_View_Live', S.Result());
        Observer.Expect('CardF_View_Live', 'open:0{0:}{1:Flag: Yes} find[=]0{0:}{1:Flag: Yes} ->No:0 shows:2 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_View_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Act('flag');
        V.SetTableView(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('CardF_View_Back', S.Result());
        Observer.Expect('CardF_View_Back', 'open:0{0:}{1:} find[=]0{0:}{1:} ->No:0 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_View_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        V.SetTableView(Row);
        V.RunModal();
        Observer.Observe('CardF_View_Never', S.Result());
        Observer.Expect('CardF_View_Never', 'open:0{0:}{1:} find[=]0{0:}{1:} ->No:0 shows:1 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_View3_Live()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('CardF_View3_Live', S.Result());
        Observer.Expect('CardF_View3_Live', 'open:3{0:Id: 1..5}{1:Flag: Yes} find[=]3{0:Id: 1..5}{1:Flag: Yes} ->No:3 shows:4 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_View3_Back()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        S.Act('flag');
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        S.Act('unflag');
        V.RunModal();
        Observer.Observe('CardF_View3_Back', S.Result());
        Observer.Expect('CardF_View3_Back', 'open:3{0:Id: 1..5}{1:} find[=]3{0:Id: 1..5}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCardF')]
    procedure CardF_View3_Never()
    var
        S: Codeunit "REC FG1 PO Set";
        Row: Record "REC FG1 G1 Row";
        V: Page "REC FG1 PO CardF";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Row.Get(3);
        Row.SetRange(Id, 1, 5);
        V.SetTableView(Row);
        V.SetRecord(Row);
        V.RunModal();
        Observer.Observe('CardF_View3_Never', S.Result());
        Observer.Expect('CardF_View3_Never', 'open:3{0:Id: 1..5}{1:} find[=]3{0:Id: 1..5}{1:} ->Yes:3 shows:3 ');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HList(var P: TestPage "REC FG1 PO List")
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;

    [ModalPageHandler]
    procedure HCard(var P: TestPage "REC FG1 PO Card")
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;

    [ModalPageHandler]
    procedure HListF(var P: TestPage "REC FG1 PO ListF")
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;

    [ModalPageHandler]
    procedure HCardF(var P: TestPage "REC FG1 PO CardF")
    var
        S: Codeunit "REC FG1 PO Set";
    begin
        S.Add('shows:' + P.Id.Value);
    end;
}
