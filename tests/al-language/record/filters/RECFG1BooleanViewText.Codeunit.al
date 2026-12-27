// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10646 (runner pull request 11262, review round 6).
// Area: the text of a filter on a Boolean field, not in filter group 1: GetView(false), GetView(true), GetFilter, then
//   SetView of the GetView(false) text on a second variable with its GetView(false), Count and GetFilter. Record (Rec_) and
//   RecordRef (Ref_).
//   Table "REC FG1 G1 Row" (declared in RECFG1SetChanges.Codeunit.al), rows 1 to 5, Flag = even.
// BC versions: 27.5, 28.5, 29.0 (measured with a standalone app; the three are equal)

codeunit 63324 "REC FG1 BV Set"
{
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

codeunit 63325 "REC FG1 BV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Rec_True()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, 'true');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_True', S.Result());
        Observer.Expect('Rec_True', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_True()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('true');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_True', S.Result());
        Observer.Expect('Ref_True', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_False()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, 'false');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_False', S.Result());
        Observer.Expect('Rec_False', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false)) filter:No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(0)) n=3 f=No ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_False()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('false');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_False', S.Result());
        Observer.Expect('Ref_False', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false)) filter:No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(0)) n=3 f=No ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Or()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, 'true|false');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_Or', S.Result());
        Observer.Expect('Rec_Or', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1|0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true|false)) filter:Yes|No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1|0)) n=5 f=Yes|No ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_Or()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('true|false');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_Or', S.Result());
        Observer.Expect('Ref_Or', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1|0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true|false)) filter:Yes|No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1|0)) n=5 f=Yes|No ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Not()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, '<>true');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_Not', S.Result());
        Observer.Expect('Rec_Not', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>true)) filter:<>Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1)) n=3 f=<>Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_Not()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('<>true');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_Not', S.Result());
        Observer.Expect('Ref_Not', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>true)) filter:<>Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1)) n=3 f=<>Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Nested()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, '(true|false)&<>false');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_Nested', S.Result());
        Observer.Expect('Rec_Nested', 'VERSION(1) SORTING(Field1) WHERE(Field2=1((1|0)&<>0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER((true|false)&<>false)) filter:(Yes|No)&<>No back:VERSION(1) SORTING(Field1) WHERE(Field2=1((1|0)&<>0)) n=2 f=(Yes|No)&<>No ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_Nested()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('(true|false)&<>false');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_Nested', S.Result());
        Observer.Expect('Ref_Nested', 'VERSION(1) SORTING(Field1) WHERE(Field2=1((1|0)&<>0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER((true|false)&<>false)) filter:(Yes|No)&<>No back:VERSION(1) SORTING(Field1) WHERE(Field2=1((1|0)&<>0)) n=2 f=(Yes|No)&<>No ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_And()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, '<>false&<>true');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_And', S.Result());
        Observer.Expect('Rec_And', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>false&<>true)) filter:<>No&<>Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) n=0 f=<>No&<>Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_And()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('<>false&<>true');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_And', S.Result());
        Observer.Expect('Ref_And', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>false&<>true)) filter:<>No&<>Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) n=0 f=<>No&<>Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Range()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, 'false..true');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_Range', S.Result());
        Observer.Expect('Rec_Range', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(0..1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..true)) filter:No..Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(0..1)) n=5 f=No..Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_Range()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('false..true');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_Range', S.Result());
        Observer.Expect('Ref_Range', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(0..1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..true)) filter:No..Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(0..1)) n=5 f=No..Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Yes()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, 'yes');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_Yes', S.Result());
        Observer.Expect('Rec_Yes', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_Yes()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('yes');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_Yes', S.Result());
        Observer.Expect('Ref_Yes', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_One()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetFilter(Flag, '1');
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_One', S.Result());
        Observer.Expect('Rec_One', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_One()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter('1');
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_One', S.Result());
        Observer.Expect('Ref_One', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_SetRange()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        R.SetRange(Flag, true);
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        Observer.Observe('Rec_SetRange', S.Result());
        Observer.Expect('Rec_SetRange', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure Ref_SetRange()
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetRange(true);
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        Observer.Observe('Ref_SetRange', S.Result());
        Observer.Expect('Ref_SetRange', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true)) filter:Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1)) n=2 f=Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure RangeForms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Rec_Ge_N', RecText('>=false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(>=0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(>=false)) filter:>=No filters:Flag: >=No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(>=0)) n=5 f=>=No ');
        Check(Observer, 'Ref_Ge_N', RefText('>=false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(>=0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(>=false)) filter:>=No filters:Flag: >=No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(>=0)) n=5 f=>=No ');
        Check(Observer, 'Rec_Ge_Y', RecText('>=true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(>=1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(>=true)) filter:>=Yes filters:Flag: >=Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(>=1)) n=2 f=>=Yes ');
        Check(Observer, 'Ref_Ge_Y', RefText('>=true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(>=1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(>=true)) filter:>=Yes filters:Flag: >=Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(>=1)) n=2 f=>=Yes ');
        Check(Observer, 'Rec_Lt_N', RecText('<false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<false)) filter:<No filters:Flag: <No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<0)) n=0 f=<No ');
        Check(Observer, 'Ref_Lt_N', RefText('<false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<false)) filter:<No filters:Flag: <No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<0)) n=0 f=<No ');
        Check(Observer, 'Rec_Lt_Y', RecText('<true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<true)) filter:<Yes filters:Flag: <Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<1)) n=3 f=<Yes ');
        Check(Observer, 'Ref_Lt_Y', RefText('<true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<true)) filter:<Yes filters:Flag: <Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<1)) n=3 f=<Yes ');
        Check(Observer, 'Rec_Le_N', RecText('<=false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<=0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<=false)) filter:<=No filters:Flag: <=No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<=0)) n=3 f=<=No ');
        Check(Observer, 'Ref_Le_N', RefText('<=false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<=0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<=false)) filter:<=No filters:Flag: <=No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<=0)) n=3 f=<=No ');
        Check(Observer, 'Rec_Le_Y', RecText('<=true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<=1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<=true)) filter:<=Yes filters:Flag: <=Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<=1)) n=5 f=<=Yes ');
        Check(Observer, 'Ref_Le_Y', RefText('<=true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<=1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<=true)) filter:<=Yes filters:Flag: <=Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<=1)) n=5 f=<=Yes ');
        Check(Observer, 'Rec_From_N', RecText('false..'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(0..)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..)) filter:No.. filters:Flag: No.. back:VERSION(1) SORTING(Field1) WHERE(Field2=1(0..)) n=5 f=No.. ');
        Check(Observer, 'Ref_From_N', RefText('false..'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(0..)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..)) filter:No.. filters:Flag: No.. back:VERSION(1) SORTING(Field1) WHERE(Field2=1(0..)) n=5 f=No.. ');
        Check(Observer, 'Rec_From_Y', RecText('true..'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1..)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true..)) filter:Yes.. filters:Flag: Yes.. back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1..)) n=2 f=Yes.. ');
        Check(Observer, 'Ref_From_Y', RefText('true..'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(1..)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true..)) filter:Yes.. filters:Flag: Yes.. back:VERSION(1) SORTING(Field1) WHERE(Field2=1(1..)) n=2 f=Yes.. ');
        Check(Observer, 'Rec_To_N', RecText('..false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(..0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(..false)) filter:..No filters:Flag: ..No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(..0)) n=3 f=..No ');
        Check(Observer, 'Ref_To_N', RefText('..false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(..0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(..false)) filter:..No filters:Flag: ..No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(..0)) n=3 f=..No ');
        Check(Observer, 'Rec_To_Y', RecText('..true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(..1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(..true)) filter:..Yes filters:Flag: ..Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(..1)) n=5 f=..Yes ');
        Check(Observer, 'Ref_To_Y', RefText('..true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(..1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(..true)) filter:..Yes filters:Flag: ..Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(..1)) n=5 f=..Yes ');
        Check(Observer, 'Rec_And_NY', RecText('<>false&<>true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>false&<>true)) filter:<>No&<>Yes filters:Flag: <>No&<>Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) n=0 f=<>No&<>Yes ');
        Check(Observer, 'Ref_And_NY', RefText('<>false&<>true'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>false&<>true)) filter:<>No&<>Yes filters:Flag: <>No&<>Yes back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>0&<>1)) n=0 f=<>No&<>Yes ');
        Check(Observer, 'Rec_And_YN', RecText('<>true&<>false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1&<>0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>true&<>false)) filter:<>Yes&<>No filters:Flag: <>Yes&<>No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1&<>0)) n=0 f=<>Yes&<>No ');
        Check(Observer, 'Ref_And_YN', RefText('<>true&<>false'), 'VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1&<>0)) named:VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>true&<>false)) filter:<>Yes&<>No filters:Flag: <>Yes&<>No back:VERSION(1) SORTING(Field1) WHERE(Field2=1(<>1&<>0)) n=0 f=<>Yes&<>No ');
        Observer.Verify();
    end;

    local procedure RecText(Filter: Text): Text
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
    begin
        S.Reset();
        R.SetFilter(Flag, Filter);
        V := R.GetView(false);
        S.Add(V);
        S.Add('named:' + R.GetView(true));
        S.Add('filter:' + R.GetFilter(Flag));
        S.Add('filters:' + R.GetFilters());
        R2.SetView(V);
        S.Add('back:' + R2.GetView(false) + ' n=' + Format(R2.Count()) + ' f=' + R2.GetFilter(Flag));
        exit(S.Result());
    end;

    local procedure RefText(Filter: Text): Text
    var
        S: Codeunit "REC FG1 BV Set";
        R: Record "REC FG1 G1 Row";
        R2: Record "REC FG1 G1 Row";
        Rr: RecordRef;
        Rr2: RecordRef;
        V: Text;
    begin
        S.Reset();
        Rr.Open(Database::"REC FG1 G1 Row");
        Rr.Field(2).SetFilter(Filter);
        V := Rr.GetView(false);
        S.Add(V);
        S.Add('named:' + Rr.GetView(true));
        S.Add('filter:' + Rr.Field(2).GetFilter());
        S.Add('filters:' + Rr.GetFilters());
        Rr2.Open(Database::"REC FG1 G1 Row");
        Rr2.SetView(V);
        S.Add('back:' + Rr2.GetView(false) + ' n=' + Format(Rr2.Count()) + ' f=' + Rr2.Field(2).GetFilter());
        exit(S.Result());
    end;

    local procedure Check(var Observer: Codeunit "Probe Observer"; CellName: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(CellName, Got);
        Observer.Expect(CellName, Want);
    end;
}
