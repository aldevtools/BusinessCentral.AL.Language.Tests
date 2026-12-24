// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-oninit-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: what a record handed to a page keeps of its view against OnInit: filter groups 2 and 4, marks, MarkedOnly
// (al-runner issues 11270 and 6924).
// BC versions: 27, 28, 29
// Measured (BC 28.5 standalone, 90 cells; the CI run of this pull request measures 27.5 and 29.0).

table 94660 "LT SQJ Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Code[10]) { }
        field(3; Grp; Code[10]) { }
        field(4; Seq; Integer) { }
        field(5; Ord; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Tag) { }
        key(K3; Ord) { }
    }
}

table 94661 "LT SQJ Cfg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; Form; Code[20]) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 94662 "LT SQJ Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Value: Text)
    begin
        if StrLen(Entries) < 1500 then
            Entries += Value + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Seed(Form: Code[20])
    var
        Row: Record "LT SQJ Row";
        Cfg: Record "LT SQJ Cfg";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 6 do begin
            Row.Init();
            Row."No." := I;
            Row.Tag := CopyStr('FEDCBA', I, 1);
            Row.Seq := I;
            Row.Ord := CopyStr('361524', I, 1);
            if I in [2, 4, 5] then
                Row.Grp := 'S'
            else
                Row.Grp := 'H';
            Row.Insert();
        end;
        Cfg.DeleteAll();
        Cfg.PK := '';
        Cfg.Form := Form;
        Cfg.Insert();
    end;

    procedure View(var Row: Record "LT SQJ Row") Result: Text
    var
        Group: Integer;
        Probe: Record "LT SQJ Row";
        I: Integer;
    begin
        Group := Row.FilterGroup();
        Result := 'g' + Format(Group) + ' ' + Row.CurrentKey() + '/' + Format(Row.Ascending(), 0, 9);
        Row.FilterGroup(0);
        Result += ' 0=' + Row.GetFilters();
        Row.FilterGroup(2);
        Result += ' 2=' + Row.GetFilters();
        Row.FilterGroup(4);
        Result += ' 4=' + Row.GetFilters();
        Row.FilterGroup(Group);
        Result += ' mo=' + Format(Row.MarkedOnly(), 0, 9) + ' m=';
        Probe.Copy(Row);
        for I := 1 to 6 do
            if Probe.Get(I) then
                if Probe.Mark() then
                    Result += Format(I);
    end;
}

page 94660 "LT SQJ List"
{
    PageType = List;
    SourceTable = "LT SQJ Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Control1)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Seq; Rec.Seq) { ApplicationArea = All; }
                field(Ord; Rec.Ord) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Cfg: Record "LT SQJ Cfg";
    begin
        if not Cfg.Get('') then
            exit;
        case Cfg.Form of
            'RESET':
                begin Rec.Reset(); end;
            'NARROW0':
                begin Rec.SetRange(Seq, 3, 4); end;
            'SAME2':
                begin Rec.FilterGroup(2); Rec.SetRange(Seq, 3, 4); Rec.FilterGroup(0); end;
            'OTHER2':
                begin Rec.FilterGroup(2); Rec.SetRange(Grp, 'S'); Rec.FilterGroup(0); end;
            'SAME4':
                begin Rec.FilterGroup(4); Rec.SetRange(Seq, 3, 4); Rec.FilterGroup(0); end;
            'OTHER4':
                begin Rec.FilterGroup(4); Rec.SetRange(Grp, 'S'); Rec.FilterGroup(0); end;
            'MARKS':
                begin Rec.Get(1); Rec.Mark(true); Rec.Get(4); Rec.Mark(true); Rec.MarkedOnly(true); end;
            'UNMARKED':
                begin Rec.MarkedOnly(false); end;
        end;
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "LT SQJ Log";
    begin
        Log.Add('O ' + Log.View(Rec));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SQJ Log";
    begin
        Log.Add('C ' + Format(Rec."No."));
    end;
}

page 94661 "LT SQJ Card"
{
    PageType = Card;
    SourceTable = "LT SQJ Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Tag; Rec.Tag) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Seq; Rec.Seq) { ApplicationArea = All; }
                field(Ord; Rec.Ord) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    var
        Cfg: Record "LT SQJ Cfg";
    begin
        if not Cfg.Get('') then
            exit;
        case Cfg.Form of
            'RESET':
                begin Rec.Reset(); end;
            'NARROW0':
                begin Rec.SetRange(Seq, 3, 4); end;
            'SAME2':
                begin Rec.FilterGroup(2); Rec.SetRange(Seq, 3, 4); Rec.FilterGroup(0); end;
            'OTHER2':
                begin Rec.FilterGroup(2); Rec.SetRange(Grp, 'S'); Rec.FilterGroup(0); end;
            'SAME4':
                begin Rec.FilterGroup(4); Rec.SetRange(Seq, 3, 4); Rec.FilterGroup(0); end;
            'OTHER4':
                begin Rec.FilterGroup(4); Rec.SetRange(Grp, 'S'); Rec.FilterGroup(0); end;
            'MARKS':
                begin Rec.Get(1); Rec.Mark(true); Rec.Get(4); Rec.Mark(true); Rec.MarkedOnly(true); end;
            'UNMARKED':
                begin Rec.MarkedOnly(false); end;
        end;
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "LT SQJ Log";
    begin
        Log.Add('O ' + Log.View(Rec));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SQJ Log";
    begin
        Log.Add('C ' + Format(Rec."No."));
    end;
}

codeunit 94663 "LT SQJ Handed View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Np: Codeunit "Probe Observer";
        Log: Codeunit "LT SQJ Log";

    [Test]
    procedure SQJ_runrec_empty_none()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.SetRange(Seq);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_empty_same2()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.SetRange(Seq);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_empty_same4()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.SetRange(Seq);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_empty_marks()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.SetRange(Seq);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2_none()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2_reset()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2_same2()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2_other2()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2f_none()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2f_reset()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2f_same2()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g2f_other2()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4_none()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4_reset()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4_same4()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4_other4()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4f_none()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4f_reset()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4f_same4()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_g4f_other4()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mo_none()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mo_reset()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mo_narrow0()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NARROW0');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mo_marks()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mo_unmarked()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('UNMARKED');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mof_none()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mof_reset()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mof_narrow0()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NARROW0');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mof_marks()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    procedure SQJ_runrec_mof_unmarked()
    var
        P: TestPage "LT SQJ List";
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('UNMARKED');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        P.Trap();
        Page.Run(Page::"LT SQJ List", Row);
        Log.Add(Read1(P));
        P.Close();
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_empty_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.SetRange(Seq);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_empty_same2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.SetRange(Seq);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_empty_same4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.SetRange(Seq);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_empty_marks()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.SetRange(Seq);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2_same2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2_other2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2f_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2f_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2f_same2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g2f_other2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4_same4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4_other4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4f_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4f_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4f_same4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_g4f_other4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mo_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mo_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mo_narrow0()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NARROW0');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mo_marks()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mo_unmarked()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('UNMARKED');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mof_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mof_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mof_narrow0()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NARROW0');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mof_marks()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('PH1')]
    procedure SQJ_handlerrec_mof_unmarked()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('UNMARKED');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.Run(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_empty_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.SetRange(Seq);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_empty_same2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.SetRange(Seq);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_empty_same4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.SetRange(Seq);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_empty_marks()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.SetRange(Seq);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4= mo=false m=;C 1;C 2;C 3;C 4;C 5;C 6;C 0;rows=1234560;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2_same2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2_other2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2=Seq: 2..5 4= mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2f_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2f_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2f_same2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g2f_other2()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER2');
        Log.Take();
        Row.FilterGroup(2); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2=Seq: 2..5 4= mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4_same4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4_other4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0= 2= 4=Seq: 2..5 mo=false m=;C 2;C 3;C 4;C 5;C 0;rows=23450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4f_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4f_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4f_same4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('SAME4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_g4f_other4()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('OTHER4');
        Log.Take();
        Row.FilterGroup(4); Row.SetRange(Seq, 2, 5); Row.FilterGroup(0); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Grp: S 2= 4=Seq: 2..5 mo=false m=;C 2;C 4;C 5;C 0;rows=2450;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mo_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mo_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mo_narrow0()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NARROW0');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mo_marks()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mo_unmarked()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('UNMARKED');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true);
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 3;C 5;C 0;rows=2350;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mof_none()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NONE');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mof_reset()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('RESET');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mof_narrow0()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('NARROW0');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mof_marks()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('MARKS');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    [Test]
    [HandlerFunctions('MH1')]
    procedure SQJ_modalrec_mof_unmarked()
    var
        Row: Record "LT SQJ Row";
    begin
        Np.Discard();
        Log.Seed('UNMARKED');
        Log.Take();
        Row.Get(5); Row.Mark(true); Row.Get(3); Row.Mark(true); Row.Get(2); Row.Mark(true); Row.MarkedOnly(true); Row.SetRange(Grp, 'S');
        Page.RunModal(Page::"LT SQJ List", Row);
        Np.Observe('at', Log.Take());
        Np.Expect('at', 'O g0 No./true 0=Marked: Yes, Grp: S 2=Marked: Yes 4=Marked: Yes mo=true m=235;C 2;C 5;C 0;rows=250;');
        Np.Verify();
    end;

    local procedure Read1(var P: TestPage "LT SQJ List") Result: Text
    var
        I: Integer;
    begin
        Result := 'rows=';
        if P.First() then begin
            Result += P."No.".Value();
            while (I < 8) and P.Next() do begin
                I += 1;
                Result += P."No.".Value();
            end;
        end;
    end;

    [PageHandler]
    procedure PH1(var P: TestPage "LT SQJ List")
    begin
        Log.Add(Read1(P));
    end;

    [ModalPageHandler]
    procedure MH1(var P: TestPage "LT SQJ List")
    begin
        Log.Add(Read1(P));
    end;
}

// An OnInit that writes no filter (marks, MarkedOnly, key, direction) on a page handed a Boolean filter, and the same
// restore for a temporary handed record.
table 94664 "LT SQJ Tmp"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Tag; Code[10]) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; Tag) { }
    }
}

page 94665 "LT SQJ Tmp List"
{
    PageType = List;
    SourceTable = "LT SQJ Tmp";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Tag; Rec.Tag) { }
                field(Flag; Rec.Flag) { }
            }
        }
    }

    trigger OnInit()
    var
        Cfg: Record "LT SQJ Cfg";
    begin
        if not Cfg.Get('') then
            exit;
        case Cfg.Form of
            'RESET':
                Rec.Reset();
            'SETRANGE':
                Rec.SetRange(Tag, 'B', 'C');
            'KEY', 'TKEY':
                Rec.SetCurrentKey(Tag);
            'ASC':
                Rec.Ascending(false);
            'MARK':
                Rec.Mark(true);
            'ONLY':
                Rec.MarkedOnly(true);
        end;
    end;

    trigger OnOpenPage()
    var
        Cfg: Record "LT SQJ Cfg";
        Log: Codeunit "LT SQJ Tmp Log";
        Group: Integer;
        Group2: Text;
        Only: Boolean;
        Total: Integer;
        Marked: Integer;
    begin
        if Cfg.Get('') then
            if CopyStr(Cfg.Form, 1, 1) = 'T' then
                Rec.SetRange(Flag, true);
        Group := Rec.FilterGroup();
        Rec.FilterGroup(2);
        Group2 := Rec.GetFilter(Tag);
        Rec.FilterGroup(Group);
        Only := Rec.MarkedOnly();
        Total := Rec.Count();
        Rec.MarkedOnly(true);
        Marked := Rec.Count();
        Rec.MarkedOnly(Only);
        Log.Add(StrSubstNo('g%1 flag=%2 tag=%3 g2=%4 mo=%5', Group, Rec.GetFilter(Flag), Rec.GetFilter(Tag), Group2, Only));
        Log.Add(StrSubstNo('key=%1 asc=%2 n=%3 m=%4 temp=%5', Rec.CurrentKey(), Rec.Ascending(), Total, Marked, Rec.IsTemporary()));
    end;
}

codeunit 94667 "LT SQJ Tmp Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Value: Text)
    begin
        Entries += Value + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 94666 "LT SQJ Tmp Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Np: Codeunit "Probe Observer";
        Log: Codeunit "LT SQJ Tmp Log";

    local procedure Fill(var Row: Record "LT SQJ Tmp"; Base: Integer)
    var
        I: Integer;
    begin
        for I := 1 to 4 do begin
            Row.Init();
            Row."No." := Base + I;
            Row.Tag := CopyStr('DCBA', I, 1);
            Row.Flag := I in [1, 3];
            Row.Insert();
        end;
    end;

    local procedure Hand(var Row: Record "LT SQJ Tmp"; Handed: Text; Base: Integer)
    begin
        case Handed of
            'DBF', 'TF':
                Row.SetRange(Flag, true);
            'TG2':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Tag, 'B', 'C');
                    Row.FilterGroup(0);
                end;
            'TMO':
                begin
                    Row.Get(Base + 2);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
        end;
    end;

    // What OnInit did changes nothing, so the expected text depends on the handed record alone.
    local procedure Expected(Handed: Text): Text
    begin
        case Handed of
            'DBF', 'DB':
                exit('g0 flag=Yes tag= g2= mo=No;key=No. asc=Yes n=2 m=0 temp=No;gf=1 first=1;');
            'TF':
                exit('g0 flag=Yes tag= g2= mo=No;key=No. asc=Yes n=2 m=0 temp=Yes;gf=1 first=11;');
            'TG2':
                exit('g0 flag= tag= g2=B..C mo=No;key=No. asc=Yes n=2 m=0 temp=Yes;gf= first=12;');
            'TMO':
                exit('g0 flag= tag= g2= mo=Yes;key=No. asc=Yes n=1 m=1 temp=Yes;gf= first=12;');
        end;
    end;

    local procedure Go(Route: Text; Handed: Text; Init: Code[20])
    var
        Cfg: Record "LT SQJ Cfg";
        Db: Record "LT SQJ Tmp";
        Temp: Record "LT SQJ Tmp" temporary;
        P: TestPage "LT SQJ Tmp List";
    begin
        Np.Discard();
        Db.DeleteAll();
        Fill(Db, 0);
        Fill(Temp, 10);
        Cfg.DeleteAll();
        Cfg.Form := Init;
        Cfg.Insert();
        Commit();
        Log.Take();
        if CopyStr(Handed, 1, 1) = 'T' then
            Hand(Temp, Handed, 10)
        else
            Hand(Db, Handed, 0);
        case Route of
            'OPEN':
                begin
                    P.OpenView();
                    Read(P);
                    P.Close();
                end;
            'TRAP':
                begin
                    P.Trap();
                    if Handed = 'DBF' then
                        Page.Run(Page::"LT SQJ Tmp List", Db)
                    else
                        Page.Run(Page::"LT SQJ Tmp List", Temp);
                    Read(P);
                    P.Close();
                end;
            'HANDLER':
                if Handed = 'DBF' then
                    Page.Run(Page::"LT SQJ Tmp List", Db)
                else
                    Page.Run(Page::"LT SQJ Tmp List", Temp);
            'MODAL':
                if Handed = 'DBF' then
                    Page.RunModal(Page::"LT SQJ Tmp List", Db)
                else
                    Page.RunModal(Page::"LT SQJ Tmp List", Temp);
        end;
        Np.Observe('at', Log.Take());
        Np.Expect('at', Expected(Handed));
        Np.Verify();
    end;

    local procedure Read(var P: TestPage "LT SQJ Tmp List")
    var
        First: Text;
    begin
        if P.First() then
            First := P."No.".Value();
        Log.Add(StrSubstNo('gf=%1 first=%2', P.Filter.GetFilter(Flag), First));
    end;

    [PageHandler]
    procedure TmpPage(var P: TestPage "LT SQJ Tmp List")
    begin
        Read(P);
    end;

    [ModalPageHandler]
    procedure TmpModal(var P: TestPage "LT SQJ Tmp List")
    begin
        Read(P);
    end;

    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_dbf_none() begin Go('MODAL', 'DBF', 'NONE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_dbf_mark() begin Go('MODAL', 'DBF', 'MARK'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_dbf_key() begin Go('MODAL', 'DBF', 'KEY'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_dbf_asc() begin Go('MODAL', 'DBF', 'ASC'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_dbf_only() begin Go('MODAL', 'DBF', 'ONLY'); end;
    [Test] procedure SQJ_tmp_trap_dbf_none() begin Go('TRAP', 'DBF', 'NONE'); end;
    [Test] procedure SQJ_tmp_trap_dbf_mark() begin Go('TRAP', 'DBF', 'MARK'); end;
    [Test] procedure SQJ_tmp_trap_dbf_key() begin Go('TRAP', 'DBF', 'KEY'); end;
    [Test] procedure SQJ_tmp_trap_dbf_asc() begin Go('TRAP', 'DBF', 'ASC'); end;
    [Test] procedure SQJ_tmp_trap_dbf_only() begin Go('TRAP', 'DBF', 'ONLY'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_dbf_none() begin Go('HANDLER', 'DBF', 'NONE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_dbf_mark() begin Go('HANDLER', 'DBF', 'MARK'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_dbf_key() begin Go('HANDLER', 'DBF', 'KEY'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_dbf_asc() begin Go('HANDLER', 'DBF', 'ASC'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_dbf_only() begin Go('HANDLER', 'DBF', 'ONLY'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_dbf_setrange() begin Go('MODAL', 'DBF', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_dbf_reset() begin Go('MODAL', 'DBF', 'RESET'); end;
    [Test] procedure SQJ_tmp_trap_dbf_setrange() begin Go('TRAP', 'DBF', 'SETRANGE'); end;
    [Test] procedure SQJ_tmp_trap_dbf_reset() begin Go('TRAP', 'DBF', 'RESET'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_dbf_setrange() begin Go('HANDLER', 'DBF', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_dbf_reset() begin Go('HANDLER', 'DBF', 'RESET'); end;
    [Test] procedure SQJ_tmp_open_db_tnone() begin Go('OPEN', 'DB', 'TNONE'); end;
    [Test] procedure SQJ_tmp_open_db_tkey() begin Go('OPEN', 'DB', 'TKEY'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tf_none() begin Go('MODAL', 'TF', 'NONE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tf_setrange() begin Go('MODAL', 'TF', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tf_reset() begin Go('MODAL', 'TF', 'RESET'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tf_key() begin Go('MODAL', 'TF', 'KEY'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tf_mark() begin Go('MODAL', 'TF', 'MARK'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tg2_none() begin Go('MODAL', 'TG2', 'NONE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tg2_setrange() begin Go('MODAL', 'TG2', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tg2_reset() begin Go('MODAL', 'TG2', 'RESET'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tg2_key() begin Go('MODAL', 'TG2', 'KEY'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tg2_mark() begin Go('MODAL', 'TG2', 'MARK'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tmo_none() begin Go('MODAL', 'TMO', 'NONE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tmo_setrange() begin Go('MODAL', 'TMO', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tmo_reset() begin Go('MODAL', 'TMO', 'RESET'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tmo_key() begin Go('MODAL', 'TMO', 'KEY'); end;
    [Test] [HandlerFunctions('TmpModal')] procedure SQJ_tmp_modal_tmo_mark() begin Go('MODAL', 'TMO', 'MARK'); end;
    [Test] procedure SQJ_tmp_trap_tf_none() begin Go('TRAP', 'TF', 'NONE'); end;
    [Test] procedure SQJ_tmp_trap_tf_setrange() begin Go('TRAP', 'TF', 'SETRANGE'); end;
    [Test] procedure SQJ_tmp_trap_tf_reset() begin Go('TRAP', 'TF', 'RESET'); end;
    [Test] procedure SQJ_tmp_trap_tf_key() begin Go('TRAP', 'TF', 'KEY'); end;
    [Test] procedure SQJ_tmp_trap_tf_mark() begin Go('TRAP', 'TF', 'MARK'); end;
    [Test] procedure SQJ_tmp_trap_tg2_none() begin Go('TRAP', 'TG2', 'NONE'); end;
    [Test] procedure SQJ_tmp_trap_tg2_setrange() begin Go('TRAP', 'TG2', 'SETRANGE'); end;
    [Test] procedure SQJ_tmp_trap_tg2_reset() begin Go('TRAP', 'TG2', 'RESET'); end;
    [Test] procedure SQJ_tmp_trap_tg2_key() begin Go('TRAP', 'TG2', 'KEY'); end;
    [Test] procedure SQJ_tmp_trap_tg2_mark() begin Go('TRAP', 'TG2', 'MARK'); end;
    [Test] procedure SQJ_tmp_trap_tmo_none() begin Go('TRAP', 'TMO', 'NONE'); end;
    [Test] procedure SQJ_tmp_trap_tmo_setrange() begin Go('TRAP', 'TMO', 'SETRANGE'); end;
    [Test] procedure SQJ_tmp_trap_tmo_reset() begin Go('TRAP', 'TMO', 'RESET'); end;
    [Test] procedure SQJ_tmp_trap_tmo_key() begin Go('TRAP', 'TMO', 'KEY'); end;
    [Test] procedure SQJ_tmp_trap_tmo_mark() begin Go('TRAP', 'TMO', 'MARK'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tf_none() begin Go('HANDLER', 'TF', 'NONE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tf_setrange() begin Go('HANDLER', 'TF', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tf_reset() begin Go('HANDLER', 'TF', 'RESET'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tf_key() begin Go('HANDLER', 'TF', 'KEY'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tf_mark() begin Go('HANDLER', 'TF', 'MARK'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tg2_none() begin Go('HANDLER', 'TG2', 'NONE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tg2_setrange() begin Go('HANDLER', 'TG2', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tg2_reset() begin Go('HANDLER', 'TG2', 'RESET'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tg2_key() begin Go('HANDLER', 'TG2', 'KEY'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tg2_mark() begin Go('HANDLER', 'TG2', 'MARK'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tmo_none() begin Go('HANDLER', 'TMO', 'NONE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tmo_setrange() begin Go('HANDLER', 'TMO', 'SETRANGE'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tmo_reset() begin Go('HANDLER', 'TMO', 'RESET'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tmo_key() begin Go('HANDLER', 'TMO', 'KEY'); end;
    [Test] [HandlerFunctions('TmpPage')] procedure SQJ_tmp_handler_tmo_mark() begin Go('HANDLER', 'TMO', 'MARK'); end;
}
