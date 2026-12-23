// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 61982-61989 (tables), 62056-62063 (tests)
// Probe: al-runner issue 10646.
// Area: the filter group of the target after CopyFilters, and the filters the target then shows per group.
// Each cell has its own table: a filter in group 1 can stay on a table for the session (P145PageRunView.al).
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 61982 "REC FG1 CG SetSrcG1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62056 "REC FG1 CG SetSrcG1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_SetSrcG1()
    var
        R, C: Record "REC FG1 CG SetSrcG1";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        SetIt(); R.FilterGroup(1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=1 gf={Flag: No} has=Yes c=2 g0={} g0has=No g1={Flag: No} g1has=Yes g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG SetSrcG1";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG SetSrcG1";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 61983 "REC FG1 CG NoSetSrcG1"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62057 "REC FG1 CG NoSetSrcG1"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_NoSetSrcG1()
    var
        R, C: Record "REC FG1 CG NoSetSrcG1";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=1 gf={} has=No c=4 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG NoSetSrcG1";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG NoSetSrcG1";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 61984 "REC FG1 CG SetSrcG0"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62058 "REC FG1 CG SetSrcG0"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_SetSrcG0()
    var
        R, C: Record "REC FG1 CG SetSrcG0";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        SetIt(); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=0 gf={} has=No c=2 g0={} g0has=No g1={Flag: No} g1has=Yes g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG SetSrcG0";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG SetSrcG0";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 61985 "REC FG1 CG NoSetSrcG2Filter"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62059 "REC FG1 CG NoSetSrcG2Filter"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_NoSetSrcG2Filter()
    var
        R, C: Record "REC FG1 CG NoSetSrcG2Filter";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(2); R.SetRange(Tag, 1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=2 gf={Tag: 1} has=Yes c=2 g0={} g0has=No g1={} g1has=No g2={Tag: 1} g2has=Yes');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG NoSetSrcG2Filter";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG NoSetSrcG2Filter";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 61986 "REC FG1 CG NoSetSrcG2Empty"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62060 "REC FG1 CG NoSetSrcG2Empty"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_NoSetSrcG2Empty()
    var
        R, C: Record "REC FG1 CG NoSetSrcG2Empty";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(2); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=2 gf={} has=No c=4 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG NoSetSrcG2Empty";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG NoSetSrcG2Empty";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 61987 "REC FG1 CG SetSrcG1TgtG2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62061 "REC FG1 CG SetSrcG1TgtG2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_SetSrcG1TgtG2()
    var
        R, C: Record "REC FG1 CG SetSrcG1TgtG2";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        SetIt(); R.FilterGroup(1); C.FilterGroup(2); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=1 gf={Flag: No} has=Yes c=2 g0={} g0has=No g1={Flag: No} g1has=Yes g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG SetSrcG1TgtG2";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG SetSrcG1TgtG2";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 61988 "REC FG1 CG NoSetSrcG0TgtG2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62062 "REC FG1 CG NoSetSrcG0TgtG2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_NoSetSrcG0TgtG2()
    var
        R, C: Record "REC FG1 CG NoSetSrcG0TgtG2";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        C.FilterGroup(2); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=0 gf={} has=No c=4 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG NoSetSrcG0TgtG2";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG NoSetSrcG0TgtG2";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 61989 "REC FG1 CG SetSrcG1G0Own"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 62063 "REC FG1 CG SetSrcG1G0Own"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_SetSrcG1G0Own()
    var
        R, C: Record "REC FG1 CG SetSrcG1G0Own";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        SetIt(); R.SetRange(Tag, 1); R.FilterGroup(1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=1 gf={Flag: No} has=Yes c=1 g0={Tag: 1} g0has=Yes g1={Flag: No} g1has=Yes g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG SetSrcG1G0Own";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG SetSrcG1G0Own";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}
