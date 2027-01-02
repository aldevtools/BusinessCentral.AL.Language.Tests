// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10646 (runner pull request 11262, review round 6).
// Area: a report or an XmlPort with a child dataitem (table element) in a parent one reads under filters in filter group 1
//   that another variable sets, removes or replaces. Parents 1 to 3 (Flag = Id <> 1, Tag = 4 - Id); each has the rows
//   Id * 10 + 1..4 (Flag = even, Tag = 5 - J). The value is what the triggers saw: "P1: " for a parent row, then child row ids.
// Test names: kind (Rep, Port) _ Link (child linked to the parent by ParId) or Free (no link) _ H0 (object variable as is) or
//   H1 (handed a child record variable that never had a filter, SetTableView) _ target _ moment.
//   Target: N child (Flag = true), P parent (Flag = true), B both, F child ParId = 2.
//   Moment: Z never; B set before the run; L1, L2 set in the first, second parent row; K0 set and removed before the run;
//   K1, K2 set before, removed in the first, second parent row; O0 set and replaced by a Tag filter before the run
//   (parent 2..3, child 1..2); O1 set before, replaced in the first parent row; I set in the first child row;
//   J set before, removed in the first child row.
// BC versions: 28.5 (measured with a standalone app, two equal runs); 27.5 and 29.0 by the corpus CI

table 63305 "REC FG1 NR Par"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } field(3; Tag; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 63306 "REC FG1 NR Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } field(2; ParId; Integer) { } field(3; Flag; Boolean) { } field(4; Tag; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63316 "REC FG1 NR Log"
{
    SingleInstance = true;

    var
        Seen: Text;
        Target: Text;
        Moment: Text;
        Par: Integer;
        Child: Integer;

    procedure Start(NewTarget: Text; NewMoment: Text)
    begin
        Target := NewTarget;
        Moment := NewMoment;
        Seen := '';
        Par := 0;
        Child := 0;
    end;

    procedure Before()
    begin
        case Moment of
            'B', 'K1', 'K2', 'J', 'O1':
                Act('set');
            'K0':
                begin
                    Act('set');
                    Act('back');
                end;
            'O0':
                begin
                    Act('set');
                    Act('other');
                end;
        end;
    end;

    procedure ParentRow(Id: Integer)
    begin
        Par += 1;
        Seen += 'P' + Format(Id) + ': ';
        case Moment + Format(Par) of
            'L11', 'L22':
                Act('set');
            'K11', 'K22':
                Act('back');
            'O11':
                Act('other');
        end;
    end;

    procedure ChildRow(Id: Integer)
    begin
        Child += 1;
        Seen += Format(Id) + ' ';
        if Child = 1 then
            case Moment of
                'I':
                    Act('set');
                'J':
                    Act('back');
            end;
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Act(What: Text)
    var
        P: Record "REC FG1 NR Par";
        R: Record "REC FG1 NR Row";
    begin
        if (Target = 'P') or (Target = 'B') then begin
            P.FilterGroup(1);
            case What of
                'set':
                    P.SetRange(Flag, true);
                'back':
                    P.SetRange(Flag);
                'other':
                    begin
                        P.SetRange(Flag);
                        P.SetRange(Tag, 2, 3);
                    end;
            end;
            P.FilterGroup(0);
        end;
        if (Target = 'N') or (Target = 'B') then begin
            R.FilterGroup(1);
            case What of
                'set':
                    R.SetRange(Flag, true);
                'back':
                    R.SetRange(Flag);
                'other':
                    begin
                        R.SetRange(Flag);
                        R.SetRange(Tag, 1, 2);
                    end;
            end;
            R.FilterGroup(0);
        end;
        if Target = 'F' then begin
            R.FilterGroup(1);
            if What = 'set' then
                R.SetRange(ParId, 2)
            else
                R.SetRange(ParId);
            R.FilterGroup(0);
        end;
    end;

    procedure Reset()
    var
        P: Record "REC FG1 NR Par";
        R: Record "REC FG1 NR Row";
        I: Integer;
        J: Integer;
    begin
        P.FilterGroup(1);
        P.SetRange(Flag);
        P.SetRange(Tag);
        P.FilterGroup(0);
        R.FilterGroup(1);
        R.SetRange(Flag);
        R.SetRange(Tag);
        R.SetRange(ParId);
        R.FilterGroup(0);
        P.Reset();
        R.Reset();
        P.DeleteAll();
        R.DeleteAll();
        for I := 1 to 3 do begin
            P.Init();
            P.Id := I;
            P.Flag := I <> 1;
            P.Tag := 4 - I;
            P.Insert();
            for J := 1 to 4 do begin
                R.Init();
                R.Id := I * 10 + J;
                R.ParId := I;
                R.Flag := J mod 2 = 0;
                R.Tag := 5 - J;
                R.Insert();
            end;
        end;
        Commit();
    end;
}

report 63301 "REC FG1 NR Rep Link"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Par; "REC FG1 NR Par")
        {
            dataitem(Rows; "REC FG1 NR Row")
            {
                DataItemLink = ParId = field(Id);
                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "REC FG1 NR Log";
                begin
                    Log.ChildRow(Rows.Id);
                end;
            }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "REC FG1 NR Log";
            begin
                Log.ParentRow(Par.Id);
            end;
        }
    }
}

xmlport 63301 "REC FG1 NR Port Link"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Par; "REC FG1 NR Par")
            {
                fieldelement(ParNo; Par.Id) { }
                tableelement(Rows; "REC FG1 NR Row")
                {
                    LinkTable = Par;
                    LinkFields = ParId = field(Id);
                    fieldelement(Id; Rows.Id) { }
                    trigger OnAfterGetRecord()
                    var
                        Log: Codeunit "REC FG1 NR Log";
                    begin
                        Log.ChildRow(Rows.Id);
                    end;
                }
                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "REC FG1 NR Log";
                begin
                    Log.ParentRow(Par.Id);
                end;
            }
        }
    }
}

report 63302 "REC FG1 NR Rep Free"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Par; "REC FG1 NR Par")
        {
            dataitem(Rows; "REC FG1 NR Row")
            {
                
                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "REC FG1 NR Log";
                begin
                    Log.ChildRow(Rows.Id);
                end;
            }
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "REC FG1 NR Log";
            begin
                Log.ParentRow(Par.Id);
            end;
        }
    }
}

xmlport 63302 "REC FG1 NR Port Free"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Par; "REC FG1 NR Par")
            {
                fieldelement(ParNo; Par.Id) { }
                tableelement(Rows; "REC FG1 NR Row")
                {
                    
                    fieldelement(Id; Rows.Id) { }
                    trigger OnAfterGetRecord()
                    var
                        Log: Codeunit "REC FG1 NR Log";
                    begin
                        Log.ChildRow(Rows.Id);
                    end;
                }
                trigger OnAfterGetRecord()
                var
                    Log: Codeunit "REC FG1 NR Log";
                begin
                    Log.ParentRow(Par.Id);
                end;
            }
        }
    }
}

codeunit 63317 "REC FG1 NR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Rep_Link_H0_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_Z', Log.Result());
        Observer.Expect('Rep_Link_H0_N_Z', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_B', Log.Result());
        Observer.Expect('Rep_Link_H0_N_B', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_L1', Log.Result());
        Observer.Expect('Rep_Link_H0_N_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_L2', Log.Result());
        Observer.Expect('Rep_Link_H0_N_L2', 'P1: 11 12 13 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_K0', Log.Result());
        Observer.Expect('Rep_Link_H0_N_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_K1', Log.Result());
        Observer.Expect('Rep_Link_H0_N_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_K2', Log.Result());
        Observer.Expect('Rep_Link_H0_N_K2', 'P1: 12 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_O0', Log.Result());
        Observer.Expect('Rep_Link_H0_N_O0', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_O1', Log.Result());
        Observer.Expect('Rep_Link_H0_N_O1', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_I', Log.Result());
        Observer.Expect('Rep_Link_H0_N_I', 'P1: 11 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_N_J', Log.Result());
        Observer.Expect('Rep_Link_H0_N_J', 'P1: 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_B', Log.Result());
        Observer.Expect('Rep_Link_H0_P_B', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_L1', Log.Result());
        Observer.Expect('Rep_Link_H0_P_L1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_L2', Log.Result());
        Observer.Expect('Rep_Link_H0_P_L2', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_K0', Log.Result());
        Observer.Expect('Rep_Link_H0_P_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_K1', Log.Result());
        Observer.Expect('Rep_Link_H0_P_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_K2', Log.Result());
        Observer.Expect('Rep_Link_H0_P_K2', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_O0', Log.Result());
        Observer.Expect('Rep_Link_H0_P_O0', 'P1: 11 12 13 14 P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_O1', Log.Result());
        Observer.Expect('Rep_Link_H0_P_O1', 'P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_I', Log.Result());
        Observer.Expect('Rep_Link_H0_P_I', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_P_J', Log.Result());
        Observer.Expect('Rep_Link_H0_P_J', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_B_B', Log.Result());
        Observer.Expect('Rep_Link_H0_B_B', 'P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_B_L1', Log.Result());
        Observer.Expect('Rep_Link_H0_B_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_B_K1', Log.Result());
        Observer.Expect('Rep_Link_H0_B_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_F_B', Log.Result());
        Observer.Expect('Rep_Link_H0_F_B', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_F_L1', Log.Result());
        Observer.Expect('Rep_Link_H0_F_L1', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_F_K0', Log.Result());
        Observer.Expect('Rep_Link_H0_F_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_F_K1', Log.Result());
        Observer.Expect('Rep_Link_H0_F_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H0_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H0_F_J', Log.Result());
        Observer.Expect('Rep_Link_H0_F_J', 'P1: P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_Z', Log.Result());
        Observer.Expect('Rep_Link_H1_N_Z', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_B', Log.Result());
        Observer.Expect('Rep_Link_H1_N_B', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_L1', Log.Result());
        Observer.Expect('Rep_Link_H1_N_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_L2', Log.Result());
        Observer.Expect('Rep_Link_H1_N_L2', 'P1: 11 12 13 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_K0', Log.Result());
        Observer.Expect('Rep_Link_H1_N_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_K1', Log.Result());
        Observer.Expect('Rep_Link_H1_N_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_K2', Log.Result());
        Observer.Expect('Rep_Link_H1_N_K2', 'P1: 12 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_O0', Log.Result());
        Observer.Expect('Rep_Link_H1_N_O0', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_O1', Log.Result());
        Observer.Expect('Rep_Link_H1_N_O1', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_I', Log.Result());
        Observer.Expect('Rep_Link_H1_N_I', 'P1: 11 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_N_J', Log.Result());
        Observer.Expect('Rep_Link_H1_N_J', 'P1: 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_B', Log.Result());
        Observer.Expect('Rep_Link_H1_P_B', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_L1', Log.Result());
        Observer.Expect('Rep_Link_H1_P_L1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_L2', Log.Result());
        Observer.Expect('Rep_Link_H1_P_L2', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_K0', Log.Result());
        Observer.Expect('Rep_Link_H1_P_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_K1', Log.Result());
        Observer.Expect('Rep_Link_H1_P_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_K2', Log.Result());
        Observer.Expect('Rep_Link_H1_P_K2', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_O0', Log.Result());
        Observer.Expect('Rep_Link_H1_P_O0', 'P1: 11 12 13 14 P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_O1', Log.Result());
        Observer.Expect('Rep_Link_H1_P_O1', 'P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_I', Log.Result());
        Observer.Expect('Rep_Link_H1_P_I', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_P_J', Log.Result());
        Observer.Expect('Rep_Link_H1_P_J', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_B_B', Log.Result());
        Observer.Expect('Rep_Link_H1_B_B', 'P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_B_L1', Log.Result());
        Observer.Expect('Rep_Link_H1_B_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_B_K1', Log.Result());
        Observer.Expect('Rep_Link_H1_B_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_F_B', Log.Result());
        Observer.Expect('Rep_Link_H1_F_B', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_F_L1', Log.Result());
        Observer.Expect('Rep_Link_H1_F_L1', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_F_K0', Log.Result());
        Observer.Expect('Rep_Link_H1_F_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_F_K1', Log.Result());
        Observer.Expect('Rep_Link_H1_F_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Link_H1_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Link";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Link_H1_F_J', Log.Result());
        Observer.Expect('Rep_Link_H1_F_J', 'P1: P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_Z', Log.Result());
        Observer.Expect('Rep_Free_H0_N_Z', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_B', Log.Result());
        Observer.Expect('Rep_Free_H0_N_B', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_L1', Log.Result());
        Observer.Expect('Rep_Free_H0_N_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_L2', Log.Result());
        Observer.Expect('Rep_Free_H0_N_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_K0', Log.Result());
        Observer.Expect('Rep_Free_H0_N_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_K1', Log.Result());
        Observer.Expect('Rep_Free_H0_N_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_K2', Log.Result());
        Observer.Expect('Rep_Free_H0_N_K2', 'P1: 12 14 22 24 32 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_O0', Log.Result());
        Observer.Expect('Rep_Free_H0_N_O0', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_O1', Log.Result());
        Observer.Expect('Rep_Free_H0_N_O1', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_I', Log.Result());
        Observer.Expect('Rep_Free_H0_N_I', 'P1: 11 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_N_J', Log.Result());
        Observer.Expect('Rep_Free_H0_N_J', 'P1: 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_B', Log.Result());
        Observer.Expect('Rep_Free_H0_P_B', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_L1', Log.Result());
        Observer.Expect('Rep_Free_H0_P_L1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_L2', Log.Result());
        Observer.Expect('Rep_Free_H0_P_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_K0', Log.Result());
        Observer.Expect('Rep_Free_H0_P_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_K1', Log.Result());
        Observer.Expect('Rep_Free_H0_P_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_K2', Log.Result());
        Observer.Expect('Rep_Free_H0_P_K2', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_O0', Log.Result());
        Observer.Expect('Rep_Free_H0_P_O0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_O1', Log.Result());
        Observer.Expect('Rep_Free_H0_P_O1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_I', Log.Result());
        Observer.Expect('Rep_Free_H0_P_I', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_P_J', Log.Result());
        Observer.Expect('Rep_Free_H0_P_J', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_B_B', Log.Result());
        Observer.Expect('Rep_Free_H0_B_B', 'P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_B_L1', Log.Result());
        Observer.Expect('Rep_Free_H0_B_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_B_K1', Log.Result());
        Observer.Expect('Rep_Free_H0_B_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_F_B', Log.Result());
        Observer.Expect('Rep_Free_H0_F_B', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_F_L1', Log.Result());
        Observer.Expect('Rep_Free_H0_F_L1', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_F_K0', Log.Result());
        Observer.Expect('Rep_Free_H0_F_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_F_K1', Log.Result());
        Observer.Expect('Rep_Free_H0_F_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H0_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H0_F_J', Log.Result());
        Observer.Expect('Rep_Free_H0_F_J', 'P1: 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_Z', Log.Result());
        Observer.Expect('Rep_Free_H1_N_Z', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_B', Log.Result());
        Observer.Expect('Rep_Free_H1_N_B', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_L1', Log.Result());
        Observer.Expect('Rep_Free_H1_N_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_L2', Log.Result());
        Observer.Expect('Rep_Free_H1_N_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_K0', Log.Result());
        Observer.Expect('Rep_Free_H1_N_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_K1', Log.Result());
        Observer.Expect('Rep_Free_H1_N_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_K2', Log.Result());
        Observer.Expect('Rep_Free_H1_N_K2', 'P1: 12 14 22 24 32 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_O0', Log.Result());
        Observer.Expect('Rep_Free_H1_N_O0', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_O1', Log.Result());
        Observer.Expect('Rep_Free_H1_N_O1', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_I', Log.Result());
        Observer.Expect('Rep_Free_H1_N_I', 'P1: 11 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_N_J', Log.Result());
        Observer.Expect('Rep_Free_H1_N_J', 'P1: 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_B', Log.Result());
        Observer.Expect('Rep_Free_H1_P_B', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_L1', Log.Result());
        Observer.Expect('Rep_Free_H1_P_L1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_L2', Log.Result());
        Observer.Expect('Rep_Free_H1_P_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_K0', Log.Result());
        Observer.Expect('Rep_Free_H1_P_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_K1', Log.Result());
        Observer.Expect('Rep_Free_H1_P_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_K2', Log.Result());
        Observer.Expect('Rep_Free_H1_P_K2', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_O0', Log.Result());
        Observer.Expect('Rep_Free_H1_P_O0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_O1', Log.Result());
        Observer.Expect('Rep_Free_H1_P_O1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_I', Log.Result());
        Observer.Expect('Rep_Free_H1_P_I', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_P_J', Log.Result());
        Observer.Expect('Rep_Free_H1_P_J', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_B_B', Log.Result());
        Observer.Expect('Rep_Free_H1_B_B', 'P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_B_L1', Log.Result());
        Observer.Expect('Rep_Free_H1_B_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_B_K1', Log.Result());
        Observer.Expect('Rep_Free_H1_B_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_F_B', Log.Result());
        Observer.Expect('Rep_Free_H1_F_B', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_F_L1', Log.Result());
        Observer.Expect('Rep_Free_H1_F_L1', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_F_K0', Log.Result());
        Observer.Expect('Rep_Free_H1_F_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_F_K1', Log.Result());
        Observer.Expect('Rep_Free_H1_F_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_Free_H1_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: Report "REC FG1 NR Rep Free";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        V.SetTableView(Child);
        Log.Before();
        V.Run();
        Observer.Observe('Rep_Free_H1_F_J', Log.Result());
        Observer.Expect('Rep_Free_H1_F_J', 'P1: 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_Z', Log.Result());
        Observer.Expect('Port_Link_H0_N_Z', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_B', Log.Result());
        Observer.Expect('Port_Link_H0_N_B', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_L1', Log.Result());
        Observer.Expect('Port_Link_H0_N_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_L2', Log.Result());
        Observer.Expect('Port_Link_H0_N_L2', 'P1: 11 12 13 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_K0', Log.Result());
        Observer.Expect('Port_Link_H0_N_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_K1', Log.Result());
        Observer.Expect('Port_Link_H0_N_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_K2', Log.Result());
        Observer.Expect('Port_Link_H0_N_K2', 'P1: 12 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_O0', Log.Result());
        Observer.Expect('Port_Link_H0_N_O0', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_O1', Log.Result());
        Observer.Expect('Port_Link_H0_N_O1', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_I', Log.Result());
        Observer.Expect('Port_Link_H0_N_I', 'P1: 11 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_N_J', Log.Result());
        Observer.Expect('Port_Link_H0_N_J', 'P1: 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_B', Log.Result());
        Observer.Expect('Port_Link_H0_P_B', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_L1', Log.Result());
        Observer.Expect('Port_Link_H0_P_L1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_L2', Log.Result());
        Observer.Expect('Port_Link_H0_P_L2', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_K0', Log.Result());
        Observer.Expect('Port_Link_H0_P_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_K1', Log.Result());
        Observer.Expect('Port_Link_H0_P_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_K2', Log.Result());
        Observer.Expect('Port_Link_H0_P_K2', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_O0', Log.Result());
        Observer.Expect('Port_Link_H0_P_O0', 'P1: 11 12 13 14 P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_O1', Log.Result());
        Observer.Expect('Port_Link_H0_P_O1', 'P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_I', Log.Result());
        Observer.Expect('Port_Link_H0_P_I', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_P_J', Log.Result());
        Observer.Expect('Port_Link_H0_P_J', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_B_B', Log.Result());
        Observer.Expect('Port_Link_H0_B_B', 'P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_B_L1', Log.Result());
        Observer.Expect('Port_Link_H0_B_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_B_K1', Log.Result());
        Observer.Expect('Port_Link_H0_B_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_F_B', Log.Result());
        Observer.Expect('Port_Link_H0_F_B', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_F_L1', Log.Result());
        Observer.Expect('Port_Link_H0_F_L1', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_F_K0', Log.Result());
        Observer.Expect('Port_Link_H0_F_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_F_K1', Log.Result());
        Observer.Expect('Port_Link_H0_F_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H0_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H0_F_J', Log.Result());
        Observer.Expect('Port_Link_H0_F_J', 'P1: P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_Z', Log.Result());
        Observer.Expect('Port_Link_H1_N_Z', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_B', Log.Result());
        Observer.Expect('Port_Link_H1_N_B', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_L1', Log.Result());
        Observer.Expect('Port_Link_H1_N_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_L2', Log.Result());
        Observer.Expect('Port_Link_H1_N_L2', 'P1: 11 12 13 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_K0', Log.Result());
        Observer.Expect('Port_Link_H1_N_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_K1', Log.Result());
        Observer.Expect('Port_Link_H1_N_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_K2', Log.Result());
        Observer.Expect('Port_Link_H1_N_K2', 'P1: 12 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_O0', Log.Result());
        Observer.Expect('Port_Link_H1_N_O0', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_O1', Log.Result());
        Observer.Expect('Port_Link_H1_N_O1', 'P1: 13 14 P2: 23 24 P3: 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_I', Log.Result());
        Observer.Expect('Port_Link_H1_N_I', 'P1: 11 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_N_J', Log.Result());
        Observer.Expect('Port_Link_H1_N_J', 'P1: 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_B', Log.Result());
        Observer.Expect('Port_Link_H1_P_B', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_L1', Log.Result());
        Observer.Expect('Port_Link_H1_P_L1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_L2', Log.Result());
        Observer.Expect('Port_Link_H1_P_L2', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_K0', Log.Result());
        Observer.Expect('Port_Link_H1_P_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_K1', Log.Result());
        Observer.Expect('Port_Link_H1_P_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_K2', Log.Result());
        Observer.Expect('Port_Link_H1_P_K2', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_O0', Log.Result());
        Observer.Expect('Port_Link_H1_P_O0', 'P1: 11 12 13 14 P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_O1', Log.Result());
        Observer.Expect('Port_Link_H1_P_O1', 'P2: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_I', Log.Result());
        Observer.Expect('Port_Link_H1_P_I', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_P_J', Log.Result());
        Observer.Expect('Port_Link_H1_P_J', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_B_B', Log.Result());
        Observer.Expect('Port_Link_H1_B_B', 'P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_B_L1', Log.Result());
        Observer.Expect('Port_Link_H1_B_L1', 'P1: 12 14 P2: 22 24 P3: 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_B_K1', Log.Result());
        Observer.Expect('Port_Link_H1_B_K1', 'P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_F_B', Log.Result());
        Observer.Expect('Port_Link_H1_F_B', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_F_L1', Log.Result());
        Observer.Expect('Port_Link_H1_F_L1', 'P1: P2: 21 22 23 24 P3: ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_F_K0', Log.Result());
        Observer.Expect('Port_Link_H1_F_K0', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_F_K1', Log.Result());
        Observer.Expect('Port_Link_H1_F_K1', 'P1: 11 12 13 14 P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Link_H1_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Link";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Link_H1_F_J', Log.Result());
        Observer.Expect('Port_Link_H1_F_J', 'P1: P2: 21 22 23 24 P3: 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_Z', Log.Result());
        Observer.Expect('Port_Free_H0_N_Z', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_B', Log.Result());
        Observer.Expect('Port_Free_H0_N_B', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_L1', Log.Result());
        Observer.Expect('Port_Free_H0_N_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_L2', Log.Result());
        Observer.Expect('Port_Free_H0_N_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_K0', Log.Result());
        Observer.Expect('Port_Free_H0_N_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_K1', Log.Result());
        Observer.Expect('Port_Free_H0_N_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_K2', Log.Result());
        Observer.Expect('Port_Free_H0_N_K2', 'P1: 12 14 22 24 32 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_O0', Log.Result());
        Observer.Expect('Port_Free_H0_N_O0', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_O1', Log.Result());
        Observer.Expect('Port_Free_H0_N_O1', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_I', Log.Result());
        Observer.Expect('Port_Free_H0_N_I', 'P1: 11 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_N_J', Log.Result());
        Observer.Expect('Port_Free_H0_N_J', 'P1: 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_B', Log.Result());
        Observer.Expect('Port_Free_H0_P_B', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_L1', Log.Result());
        Observer.Expect('Port_Free_H0_P_L1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_L2', Log.Result());
        Observer.Expect('Port_Free_H0_P_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_K0', Log.Result());
        Observer.Expect('Port_Free_H0_P_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_K1', Log.Result());
        Observer.Expect('Port_Free_H0_P_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_K2', Log.Result());
        Observer.Expect('Port_Free_H0_P_K2', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_O0', Log.Result());
        Observer.Expect('Port_Free_H0_P_O0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_O1', Log.Result());
        Observer.Expect('Port_Free_H0_P_O1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_I', Log.Result());
        Observer.Expect('Port_Free_H0_P_I', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_P_J', Log.Result());
        Observer.Expect('Port_Free_H0_P_J', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_B_B', Log.Result());
        Observer.Expect('Port_Free_H0_B_B', 'P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_B_L1', Log.Result());
        Observer.Expect('Port_Free_H0_B_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_B_K1', Log.Result());
        Observer.Expect('Port_Free_H0_B_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_F_B', Log.Result());
        Observer.Expect('Port_Free_H0_F_B', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_F_L1', Log.Result());
        Observer.Expect('Port_Free_H0_F_L1', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_F_K0', Log.Result());
        Observer.Expect('Port_Free_H0_F_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_F_K1', Log.Result());
        Observer.Expect('Port_Free_H0_F_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H0_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        Blob.Data.CreateOutStream(Os);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H0_F_J', Log.Result());
        Observer.Expect('Port_Free_H0_F_J', 'P1: 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_Z()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'Z');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_Z', Log.Result());
        Observer.Expect('Port_Free_H1_N_Z', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_B', Log.Result());
        Observer.Expect('Port_Free_H1_N_B', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_L1', Log.Result());
        Observer.Expect('Port_Free_H1_N_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'L2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_L2', Log.Result());
        Observer.Expect('Port_Free_H1_N_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_K0', Log.Result());
        Observer.Expect('Port_Free_H1_N_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_K1', Log.Result());
        Observer.Expect('Port_Free_H1_N_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'K2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_K2', Log.Result());
        Observer.Expect('Port_Free_H1_N_K2', 'P1: 12 14 22 24 32 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_O0', Log.Result());
        Observer.Expect('Port_Free_H1_N_O0', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'O1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_O1', Log.Result());
        Observer.Expect('Port_Free_H1_N_O1', 'P1: 13 14 23 24 33 34 P2: 13 14 23 24 33 34 P3: 13 14 23 24 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'I');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_I', Log.Result());
        Observer.Expect('Port_Free_H1_N_I', 'P1: 11 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_N_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('N', 'J');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_N_J', Log.Result());
        Observer.Expect('Port_Free_H1_N_J', 'P1: 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_B', Log.Result());
        Observer.Expect('Port_Free_H1_P_B', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_L1', Log.Result());
        Observer.Expect('Port_Free_H1_P_L1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_L2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'L2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_L2', Log.Result());
        Observer.Expect('Port_Free_H1_P_L2', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_K0', Log.Result());
        Observer.Expect('Port_Free_H1_P_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_K1', Log.Result());
        Observer.Expect('Port_Free_H1_P_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_K2()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'K2');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_K2', Log.Result());
        Observer.Expect('Port_Free_H1_P_K2', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_O0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_O0', Log.Result());
        Observer.Expect('Port_Free_H1_P_O0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_O1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'O1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_O1', Log.Result());
        Observer.Expect('Port_Free_H1_P_O1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_I()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'I');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_I', Log.Result());
        Observer.Expect('Port_Free_H1_P_I', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_P_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('P', 'J');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_P_J', Log.Result());
        Observer.Expect('Port_Free_H1_P_J', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_B_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_B_B', Log.Result());
        Observer.Expect('Port_Free_H1_B_B', 'P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_B_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_B_L1', Log.Result());
        Observer.Expect('Port_Free_H1_B_L1', 'P1: 12 14 22 24 32 34 P2: 12 14 22 24 32 34 P3: 12 14 22 24 32 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_B_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('B', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_B_K1', Log.Result());
        Observer.Expect('Port_Free_H1_B_K1', 'P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_F_B()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'B');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_F_B', Log.Result());
        Observer.Expect('Port_Free_H1_F_B', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_F_L1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'L1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_F_L1', Log.Result());
        Observer.Expect('Port_Free_H1_F_L1', 'P1: 21 22 23 24 P2: 21 22 23 24 P3: 21 22 23 24 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_F_K0()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K0');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_F_K0', Log.Result());
        Observer.Expect('Port_Free_H1_F_K0', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_F_K1()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'K1');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_F_K1', Log.Result());
        Observer.Expect('Port_Free_H1_F_K1', 'P1: 11 12 13 14 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_Free_H1_F_J()
    var
        Child: Record "REC FG1 NR Row";
        Log: Codeunit "REC FG1 NR Log";
        V: XmlPort "REC FG1 NR Port Free";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Start('F', 'J');
        Blob.Data.CreateOutStream(Os);
        V.SetTableView(Child);
        Log.Before();
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_Free_H1_F_J', Log.Result());
        Observer.Expect('Port_Free_H1_F_J', 'P1: 21 22 23 24 31 32 33 34 P2: 11 12 13 14 21 22 23 24 31 32 33 34 P3: 11 12 13 14 21 22 23 24 31 32 33 34 ');
        Observer.Verify();
    end;
}
