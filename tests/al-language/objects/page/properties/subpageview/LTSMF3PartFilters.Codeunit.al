// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpageview-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables LT F3 Head / LT F3 Line, LT F3 Part Log and LT F3 Part Data of F3PartFixtures.al; own pages 89250 - 89253, test codeunit 89254
// Facts: the neighbour F3PartTests.al pins the reads of a part whose SubPageView names its linked field (filter('H1|H2'), <> 'H3', const('ZZZ')).
//   This file pins the filters the part's Rec holds in each filter group (0 to 7) for the linked field and GetFilters, read in OnFindRecord and
//   OnOpenPage, and the rows the TestPage part shows, on host H1 and after the host moves to H3 (outside the view of the filter and <> hosts).
// BC answers: in OnOpenPage the part holds the SubPageView in filter group 4 (current group 0, GetFilters empty); from the first OnFindRecord
//   on, group 4 holds only the link value of the host row (the view on the same field is replaced), so the part lists the host's rows also for
//   a host outside the view.
// BC versions: 27, 28, 29

page 89250 "LT SM F3 Filter Part"
{
    PageType = ListPart;
    SourceTable = "LT F3 Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(HeadCtl; Rec."Head Code") { ApplicationArea = All; }
                field(LineNoCtl; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT F3 Part Log";
    begin
        Log.Add('Open' + Groups());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT F3 Part Log";
        Found: Boolean;
    begin
        Log.Add('Find' + Groups());
        Found := Rec.Find(Which);
        exit(Found);
    end;

    local procedure Groups(): Text
    var
        Saved: Integer;
        G: Integer;
        Result: Text;
    begin
        Saved := Rec.FilterGroup();
        for G := 0 to 7 do begin
            Rec.FilterGroup(G);
            if Rec.GetFilter("Head Code") <> '' then
                Result += ' g' + Format(G) + '=[' + Rec.GetFilter("Head Code") + ']';
        end;
        Rec.FilterGroup(Saved);
        exit('(group ' + Format(Saved) + Result + ' all=[' + Rec.GetFilters() + '])');
    end;
}

page 89251 "LT SM F3 Host Filter"
{
    PageType = Card;
    SourceTable = "ALT Shape 08";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec."Code") { ApplicationArea = All; }
            part(Lines; "LT SM F3 Filter Part")
            {
                ApplicationArea = All;
                SubPageView = where("Head Code" = filter('H1|H2'));
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}

page 89252 "LT SM F3 Host NotEqual"
{
    PageType = Card;
    SourceTable = "ALT Shape 08";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec."Code") { ApplicationArea = All; }
            part(Lines; "LT SM F3 Filter Part")
            {
                ApplicationArea = All;
                SubPageView = where("Head Code" = filter(<> 'H3'));
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}

page 89253 "LT SM F3 Host Const"
{
    PageType = Card;
    SourceTable = "ALT Shape 08";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec."Code") { ApplicationArea = All; }
            part(Lines; "LT SM F3 Filter Part")
            {
                ApplicationArea = All;
                SubPageView = where("Head Code" = const('ZZZ'));
                SubPageLink = "Head Code" = field("Code");
            }
        }
    }
}

codeunit 89254 "LT SM F3 Part Filters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Step(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Log: Codeunit "LT F3 Part Log";
    begin
        Observer.Observe(Name, Log.Dump());
        Log.Reset();
    end;

    // The part's OnOpenPage ran once or twice at open between runs of BC 27.5 (not an oracle): only its first entry and the first Find entry are kept.
    local procedure StepOpen(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "LT F3 Part Log";
        Entry: Text;
        FirstFind: Text;
        Entries: List of [Text];
    begin
        Entries := Log.Dump().Split(';');
        foreach Entry in Entries do
            if (FirstFind = '') and Entry.StartsWith('Find') then
                FirstFind := Entry;
        Observer.Observe('open first entry', Entries.Get(1));
        Observer.Observe('open first find', FirstFind);
        Log.Reset();
    end;

    [Test]
    procedure FilterView_GroupsAndRows()
    var
        Observer: Codeunit "Probe Observer";
        Data: Codeunit "LT F3 Part Data";
        Doc: TestPage "LT SM F3 Host Filter";
        Rows: Text;
    begin
        Data.Seed(3);
        Doc.OpenView();
        StepOpen(Observer);
        Rows := '';
        if Doc.Lines.First() then
            repeat
                Rows += ' ' + Doc.Lines.HeadCtl.Value() + '/' + Doc.Lines.LineNoCtl.Value();
            until not Doc.Lines.Next();
        Observer.Observe('rows H1', Rows);
        Step(Observer, 'after rows H1');
        Doc.Last();
        Step(Observer, 'move to H3');
        Rows := '';
        if Doc.Lines.First() then
            repeat
                Rows += ' ' + Doc.Lines.HeadCtl.Value() + '/' + Doc.Lines.LineNoCtl.Value();
            until not Doc.Lines.Next();
        Observer.Observe('rows H3', Rows);
        Doc.Close();
        Observer.Expect('open first entry', 'Open(group 0 g4=[H1|H2] all=[])');
        Observer.Expect('open first find', 'Find(group 0 g4=[H1] all=[])');
        Observer.Expect('rows H1', ' H1/10000 H1/20000 H1/30000');
        Observer.Expect('after rows H1', '');
        Observer.Expect('move to H3', 'Find(group 0 g4=[H3] all=[])');
        Observer.Expect('rows H3', ' H3/10000 H3/20000 H3/30000');
        Observer.Verify();
    end;

    [Test]
    procedure NotEqualView_GroupsAndRows()
    var
        Observer: Codeunit "Probe Observer";
        Data: Codeunit "LT F3 Part Data";
        Doc: TestPage "LT SM F3 Host NotEqual";
        Rows: Text;
    begin
        Data.Seed(3);
        Doc.OpenView();
        StepOpen(Observer);
        Rows := '';
        if Doc.Lines.First() then
            repeat
                Rows += ' ' + Doc.Lines.HeadCtl.Value() + '/' + Doc.Lines.LineNoCtl.Value();
            until not Doc.Lines.Next();
        Observer.Observe('rows H1', Rows);
        Step(Observer, 'after rows H1');
        Doc.Last();
        Step(Observer, 'move to H3');
        Rows := '';
        if Doc.Lines.First() then
            repeat
                Rows += ' ' + Doc.Lines.HeadCtl.Value() + '/' + Doc.Lines.LineNoCtl.Value();
            until not Doc.Lines.Next();
        Observer.Observe('rows H3', Rows);
        Doc.Close();
        Observer.Expect('open first entry', 'Open(group 0 g4=[<>H3] all=[])');
        Observer.Expect('open first find', 'Find(group 0 g4=[H1] all=[])');
        Observer.Expect('rows H1', ' H1/10000 H1/20000 H1/30000');
        Observer.Expect('after rows H1', '');
        Observer.Expect('move to H3', 'Find(group 0 g4=[H3] all=[])');
        Observer.Expect('rows H3', ' H3/10000 H3/20000 H3/30000');
        Observer.Verify();
    end;

    [Test]
    procedure ConstView_GroupsAndRows()
    var
        Observer: Codeunit "Probe Observer";
        Data: Codeunit "LT F3 Part Data";
        Doc: TestPage "LT SM F3 Host Const";
        Rows: Text;
    begin
        Data.Seed(3);
        Doc.OpenView();
        StepOpen(Observer);
        Rows := '';
        if Doc.Lines.First() then
            repeat
                Rows += ' ' + Doc.Lines.HeadCtl.Value() + '/' + Doc.Lines.LineNoCtl.Value();
            until not Doc.Lines.Next();
        Observer.Observe('rows H1', Rows);
        Step(Observer, 'after rows H1');
        Doc.Close();
        Observer.Expect('open first entry', 'Open(group 0 g4=[ZZZ] all=[])');
        Observer.Expect('open first find', 'Find(group 0 g4=[H1] all=[])');
        Observer.Expect('rows H1', ' H1/10000 H1/20000 H1/30000');
        Observer.Expect('after rows H1', '');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        Hdr: Record "W1 Hdr";
        Line: Record "W1 Line";
    begin
        Hdr.DeleteAll();
        Line.DeleteAll();
        Hdr.Id := 1;
        Hdr.Insert();
        Hdr.Id := 2;
        Hdr.Insert();
        Hdr.Id := 3;
        Hdr.Insert();
        InsertLine(11, 1, 'a');
        InsertLine(12, 1, 'b');
        InsertLine(13, 1, 'c');
        InsertLine(21, 3, 'x');
        InsertLine(22, 3, 'y');
        InsertLine(31, 11, 'd1');
        InsertLine(32, 11, 'd2');
        InsertLine(33, 12, 'e1');
        InsertLine(41, 2, 'h2');
        InsertLine(90, 0, 'blank-linked');
        Log.SetRefuseClose(false);
        Log.Take();
    end;

    local procedure InsertLine(Id: Integer; HdrId: Integer; Name: Text)
    var
        Line: Record "W1 Line";
    begin
        Line.Init();
        Line.Id := Id;
        Line.HdrId := HdrId;
        Line.Name := CopyStr(Name, 1, MaxStrLen(Line.Name));
        Line.Insert();
    end;

    local procedure ViewRows(var Host: TestPage "W1 Part Host View"): Text
    var
        Result: Text;
    begin
        if Host.Lines.First() then
            repeat
                Result += Host.Lines.Id.Value() + ' ';
            until not Host.Lines.Next();
        exit(Result);
    end;

    // ---------- md:127 ----------

    [Test]
    procedure SubPageView_AndLink_OnTheSameField()
    var
        Host: TestPage "W1 Part Host View";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Host.OpenEdit();
        Observer.Observe('host1_rows', ViewRows(Host));
        Host.GoToKey(2);
        Observer.Observe('host2_rows', ViewRows(Host));
        Host.GoToKey(3);
        Observer.Observe('host3_rows', ViewRows(Host));
        Host.GoToKey(1);
        Observer.Observe('host1_rows_again', ViewRows(Host));
        Host.Close();
        Observer.Expect('host1_rows', '11 12 13 0 ');
        Observer.Expect('host2_rows', '41 0 ');
        Observer.Expect('host3_rows', '21 22 0 ');
        Observer.Expect('host1_rows_again', '11 12 13 0 ');
        Observer.Verify();
    end;

    var
        Log: Codeunit "W1 Part Log";
}
