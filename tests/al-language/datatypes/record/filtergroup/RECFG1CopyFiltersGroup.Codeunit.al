// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables and tests from 63000 on
// Probe: al-runner issue 10646.
// Area: the filter group of the target after CopyFilters, and the filters the target then shows per group.
// Each cell has its own table: a filter in group 1 can stay on a table for the session (P145PageRunView.al).
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63080 "REC FG1 CG SetSrcG1"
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

codeunit 63225 "REC FG1 CG SetSrcG1"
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

table 63081 "REC FG1 CG NoSetSrcG1"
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

codeunit 63226 "REC FG1 CG NoSetSrcG1"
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

table 63082 "REC FG1 CG SetSrcG0"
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

codeunit 63229 "REC FG1 CG SetSrcG0"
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

table 63083 "REC FG1 CG NoSetSrcG2Filter"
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

codeunit 63230 "REC FG1 CG NoSetSrcG2Filter"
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

table 63084 "REC FG1 CG NoSetSrcG2Empty"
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

codeunit 63231 "REC FG1 CG NoSetSrcG2Empty"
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

table 63085 "REC FG1 CG SetSrcG1TgtG2"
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

codeunit 63233 "REC FG1 CG SetSrcG1TgtG2"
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

table 63086 "REC FG1 CG NoSetSrcG0TgtG2"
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

codeunit 63236 "REC FG1 CG NoSetSrcG0TgtG2"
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

table 63087 "REC FG1 CG SetSrcG1G0Own"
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

codeunit 63237 "REC FG1 CG SetSrcG1G0Own"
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

table 63088 "REC FG1 CG SrcG10Filter"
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

codeunit 63238 "REC FG1 CG SrcG10Filter"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_SrcG10Filter()
    var
        R, C: Record "REC FG1 CG SrcG10Filter";
        T: Record "REC FG1 CG SrcG10Filter" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(10); R.SetRange(Tag, 1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=10 gf={Tag: 1} has=Yes c=2 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG SrcG10Filter";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG SrcG10Filter";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63089 "REC FG1 CG SrcGm1Filter"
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

codeunit 63239 "REC FG1 CG SrcGm1Filter"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_SrcGm1Filter()
    var
        R, C: Record "REC FG1 CG SrcGm1Filter";
        T: Record "REC FG1 CG SrcGm1Filter" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(-1); R.SetRange(Tag, 1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=-1 gf={Tag: 1} has=Yes c=2 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG SrcGm1Filter";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG SrcGm1Filter";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63090 "REC FG1 CG TmpSrcG2"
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

codeunit 63242 "REC FG1 CG TmpSrcG2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_TmpSrcG2()
    var
        R, C: Record "REC FG1 CG TmpSrcG2";
        T: Record "REC FG1 CG TmpSrcG2" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        T.FilterGroup(2); T.SetRange(Tag, 1); C.CopyFilters(T); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=2 gf={Tag: 1} has=Yes c=2 g0={} g0has=No g1={} g1has=No g2={Tag: 1} g2has=Yes');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG TmpSrcG2";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG TmpSrcG2";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63091 "REC FG1 CG TmpTgtSrcG2"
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

codeunit 63243 "REC FG1 CG TmpTgtSrcG2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_TmpTgtSrcG2()
    var
        R, C: Record "REC FG1 CG TmpTgtSrcG2";
        T: Record "REC FG1 CG TmpTgtSrcG2" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(2); R.SetRange(Tag, 1); T.CopyFilters(R); O += 'tfg=' + Format(T.FilterGroup()) + ' '; O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'tfg=2 fg=0 gf={} has=No c=4 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG TmpTgtSrcG2";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG TmpTgtSrcG2";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63092 "REC FG1 CG TwiceBack"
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

codeunit 63244 "REC FG1 CG TwiceBack"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_TwiceBack()
    var
        R, C: Record "REC FG1 CG TwiceBack";
        T: Record "REC FG1 CG TwiceBack" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(2); C.CopyFilters(R); R.FilterGroup(0); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=0 gf={} has=No c=4 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG TwiceBack";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG TwiceBack";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63093 "REC FG1 CG SetTgtG1SrcG0"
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

codeunit 63246 "REC FG1 CG SetTgtG1SrcG0"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_SetTgtG1SrcG0()
    var
        R, C: Record "REC FG1 CG SetTgtG1SrcG0";
        T: Record "REC FG1 CG SetTgtG1SrcG0" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        SetIt(); C.FilterGroup(1); R.SetRange(Tag, 1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=0 gf={Tag: 1} has=Yes c=1 g0={Tag: 1} g0has=Yes g1={Flag: No} g1has=Yes g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG SetTgtG1SrcG0";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG SetTgtG1SrcG0";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63094 "REC FG1 CG TgtG1SrcG0"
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

codeunit 63249 "REC FG1 CG TgtG1SrcG0"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_TgtG1SrcG0()
    var
        R, C: Record "REC FG1 CG TgtG1SrcG0";
        T: Record "REC FG1 CG TgtG1SrcG0" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        C.FilterGroup(1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=0 gf={} has=No c=4 g0={} g0has=No g1={} g1has=No g2={} g2has=No');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG TgtG1SrcG0";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG TgtG1SrcG0";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}

table 63095 "REC FG1 CG TgtG1SrcG2"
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

codeunit 63250 "REC FG1 CG TgtG1SrcG2"
{
    Subtype = Test;

    [Test]
    procedure CopyFilters_TgtG1SrcG2()
    var
        R, C: Record "REC FG1 CG TgtG1SrcG2";
        T: Record "REC FG1 CG TgtG1SrcG2" temporary;
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Add(1, 1, false);
        Add(2, 2, true);
        Add(3, 3, false);
        Add(4, 1, true);
        R.FilterGroup(2); R.SetRange(Tag, 1); C.FilterGroup(1); C.CopyFilters(R); O += 'fg=' + Format(C.FilterGroup()) + ' gf={' + C.GetFilters() + '} has=' + Format(C.HasFilter()) + ' c=' + Format(C.Count()); C.FilterGroup(0); O += ' g0={' + C.GetFilters() + '} g0has=' + Format(C.HasFilter()); C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} g1has=' + Format(C.HasFilter()); C.FilterGroup(2); O += ' g2={' + C.GetFilters() + '} g2has=' + Format(C.HasFilter()); 
        Observer.Observe('o', O);
        Observer.Expect('o', 'fg=2 gf={Tag: 1} has=Yes c=2 g0={} g0has=No g1={} g1has=No g2={Tag: 1} g2has=Yes');
        Observer.Verify();
    end;

    local procedure Add(NewId: Integer; NewTag: Integer; NewFlag: Boolean)
    var
        Row: Record "REC FG1 CG TgtG1SrcG2";
    begin
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Insert();
    end;

    local procedure SetIt()
    var
        S: Record "REC FG1 CG TgtG1SrcG2";
    begin
        S.FilterGroup(1);
        S.SetRange(Flag, false);
        S.FilterGroup(0);
    end;
}
