// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-saverecord-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, pages, page extensions and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): CurrPage.SaveRecord, Update(true) and Update(false) called from OnBeforeValidate or OnAfterValidate
//   of a page extension, on a part control and on a host control that calls the part, on a Document a Create action opened.
//   Control names: P_ = on the part (bound to Extra), H_ = on the host (bound to Ship). N / O = without / with an own
//   OnValidate. B / A = OnBeforeValidate / OnAfterValidate. S / T / F = SaveRecord / Update(true) / Update(false).
//   Test names: A_ = part control, first write into the part. B_ = the same after a pending edit of Name. C_ = B_ with a
//   blank link key. H_ = host control after a pending edit of Name. K_ = H_ with a blank link key.
//   Log: x = the extension trigger ran, v = the control's own OnValidate ran, p = after the edit of Name, t = before Close.
//   Each test asserts the whole log of triggers, rows read and stored values.
// Measured on 28.5.

table 88190 "RPM XS Doc"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Ship; Code[10]) { }
        field(3; PartKey; Code[10]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "RPM XS Log";
    begin
        Log.Add(StrSubstNo('t.mod[%1]', Ship));
    end;
}

table 88191 "RPM XS Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; PartKey; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Name; Text[30]) { }
        field(4; Extra; Text[30]) { }
    }
    keys { key(PK; PartKey, "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "RPM XS Log";
    begin
        Log.Add(StrSubstNo('r.mod[%1,%2,%3]', "Line No.", Name, Extra));
    end;
}

codeunit 88192 "RPM XS Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Blank: Boolean;

    procedure Reset(NewBlank: Boolean)
    begin
        Entries := '';
        Blank := NewBlank;
    end;

    procedure IsBlank(): Boolean
    begin
        exit(Blank);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Row(Step: Text)
    var
        R: Record "RPM XS Row";
        K: Code[10];
    begin
        if not Blank then
            K := 'P1';
        if R.Get(K, 1) then
            Add(StrSubstNo('%1{%2,%3}', Step, R.Name, R.Extra))
        else
            Add(Step + '{none}');
    end;
}

page 88193 "RPM XS Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "RPM XS Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("Line No."; Rec."Line No.") { }
                field(Name; Rec.Name) { }
                field(P_NBS; Rec.Extra) { }
                field(P_NBT; Rec.Extra) { }
                field(P_NBF; Rec.Extra) { }
                field(P_NAS; Rec.Extra) { }
                field(P_NAT; Rec.Extra) { }
                field(P_NAF; Rec.Extra) { }
                field(P_OBS; Rec.Extra) { trigger OnValidate() begin Log.Row('v'); end; }
                field(P_OBT; Rec.Extra) { trigger OnValidate() begin Log.Row('v'); end; }
                field(P_OBF; Rec.Extra) { trigger OnValidate() begin Log.Row('v'); end; }
                field(P_OAS; Rec.Extra) { trigger OnValidate() begin Log.Row('v'); end; }
                field(P_OAT; Rec.Extra) { trigger OnValidate() begin Log.Row('v'); end; }
                field(P_OAF; Rec.Extra) { trigger OnValidate() begin Log.Row('v'); end; }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add(StrSubstNo('p.mod[%1,%2>%3,%4>%5]', Rec."Line No.", xRec.Name, Rec.Name, xRec.Extra, Rec.Extra));
        exit(true);
    end;

    var
        Log: Codeunit "RPM XS Log";
}

pageextension 88193 "RPM XS Part Ext" extends "RPM XS Part"
{
    layout
    {
        modify(P_NBS) { trigger OnBeforeValidate() begin CurrPage.SaveRecord(); XLog.Row('x'); end; }
        modify(P_NBT) { trigger OnBeforeValidate() begin CurrPage.Update(true); XLog.Row('x'); end; }
        modify(P_NBF) { trigger OnBeforeValidate() begin CurrPage.Update(false); XLog.Row('x'); end; }
        modify(P_NAS) { trigger OnAfterValidate() begin CurrPage.SaveRecord(); XLog.Row('x'); end; }
        modify(P_NAT) { trigger OnAfterValidate() begin CurrPage.Update(true); XLog.Row('x'); end; }
        modify(P_NAF) { trigger OnAfterValidate() begin CurrPage.Update(false); XLog.Row('x'); end; }
        modify(P_OBS) { trigger OnBeforeValidate() begin CurrPage.SaveRecord(); XLog.Row('x'); end; }
        modify(P_OBT) { trigger OnBeforeValidate() begin CurrPage.Update(true); XLog.Row('x'); end; }
        modify(P_OBF) { trigger OnBeforeValidate() begin CurrPage.Update(false); XLog.Row('x'); end; }
        modify(P_OAS) { trigger OnAfterValidate() begin CurrPage.SaveRecord(); XLog.Row('x'); end; }
        modify(P_OAT) { trigger OnAfterValidate() begin CurrPage.Update(true); XLog.Row('x'); end; }
        modify(P_OAF) { trigger OnAfterValidate() begin CurrPage.Update(false); XLog.Row('x'); end; }
    }

    var
        XLog: Codeunit "RPM XS Log";
}

page 88194 "RPM XS Host"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "RPM XS Doc";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(H_NBS; Rec.Ship) { }
            field(H_NBT; Rec.Ship) { }
            field(H_NBF; Rec.Ship) { }
            field(H_NAS; Rec.Ship) { }
            field(H_NAT; Rec.Ship) { }
            field(H_NAF; Rec.Ship) { }
            field(H_OBS; Rec.Ship) { trigger OnValidate() begin Log.Row('v'); end; }
            field(H_OBT; Rec.Ship) { trigger OnValidate() begin Log.Row('v'); end; }
            field(H_OBF; Rec.Ship) { trigger OnValidate() begin Log.Row('v'); end; }
            field(H_OAS; Rec.Ship) { trigger OnValidate() begin Log.Row('v'); end; }
            field(H_OAT; Rec.Ship) { trigger OnValidate() begin Log.Row('v'); end; }
            field(H_OAF; Rec.Ship) { trigger OnValidate() begin Log.Row('v'); end; }
        }
        area(FactBoxes) { part(Info; "RPM XS Part") { SubPageLink = PartKey = field(PartKey); } }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        if not Log.IsBlank() then
            Rec.PartKey := 'P1';
    end;

    var
        Log: Codeunit "RPM XS Log";
}

pageextension 88194 "RPM XS Host Ext" extends "RPM XS Host"
{
    layout
    {
        modify(H_NBS) { trigger OnBeforeValidate() begin CurrPage.Info.Page.SaveRecord(); XLog.Row('x'); end; }
        modify(H_NBT) { trigger OnBeforeValidate() begin CurrPage.Info.Page.Update(true); XLog.Row('x'); end; }
        modify(H_NBF) { trigger OnBeforeValidate() begin CurrPage.Info.Page.Update(false); XLog.Row('x'); end; }
        modify(H_NAS) { trigger OnAfterValidate() begin CurrPage.Info.Page.SaveRecord(); XLog.Row('x'); end; }
        modify(H_NAT) { trigger OnAfterValidate() begin CurrPage.Info.Page.Update(true); XLog.Row('x'); end; }
        modify(H_NAF) { trigger OnAfterValidate() begin CurrPage.Info.Page.Update(false); XLog.Row('x'); end; }
        modify(H_OBS) { trigger OnBeforeValidate() begin CurrPage.Info.Page.SaveRecord(); XLog.Row('x'); end; }
        modify(H_OBT) { trigger OnBeforeValidate() begin CurrPage.Info.Page.Update(true); XLog.Row('x'); end; }
        modify(H_OBF) { trigger OnBeforeValidate() begin CurrPage.Info.Page.Update(false); XLog.Row('x'); end; }
        modify(H_OAS) { trigger OnAfterValidate() begin CurrPage.Info.Page.SaveRecord(); XLog.Row('x'); end; }
        modify(H_OAT) { trigger OnAfterValidate() begin CurrPage.Info.Page.Update(true); XLog.Row('x'); end; }
        modify(H_OAF) { trigger OnAfterValidate() begin CurrPage.Info.Page.Update(false); XLog.Row('x'); end; }
    }

    var
        XLog: Codeunit "RPM XS Log";
}

page 88195 "RPM XS Launcher"
{
    PageType = Card;
    ApplicationArea = All;

    actions
    {
        area(Processing)
        {
            action(NewHost) { RunObject = page "RPM XS Host"; RunPageMode = Create; }
        }
    }
}

codeunit 88196 "RPM Part Save From Ext"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPM XS Log";
        L: TestPage "RPM XS Launcher";

    [Test] procedure A_NBS() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_NBS.SetValue('X1'); Cl(P, 'p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_NBT() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_NBT.SetValue('X1'); Cl(P, 'p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_NBF() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_NBF.SetValue('X1'); Cl(P, 'x{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure A_NAS() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_NAS.SetValue('X1'); Cl(P, 'p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_NAT() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_NAT.SetValue('X1'); Cl(P, 'p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_NAF() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_NAF.SetValue('X1'); Cl(P, 'x{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure A_OBS() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_OBS.SetValue('X1'); Cl(P, 'p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} v{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_OBT() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_OBT.SetValue('X1'); Cl(P, 'p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} v{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_OBF() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_OBF.SetValue('X1'); Cl(P, 'x{N0,} v{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure A_OAS() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_OAS.SetValue('X1'); Cl(P, 'v{N0,} p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_OAT() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_OAT.SetValue('X1'); Cl(P, 'v{N0,} p.mod[1,N0>N0,>X1] r.mod[1,N0,X1] x{N0,X1} t{N0,X1} end{N0,X1}'); end;
    [Test] procedure A_OAF() var P: TestPage "RPM XS Host"; begin Create(P, false); P.Info.P_OAF.SetValue('X1'); Cl(P, 'v{N0,} x{N0,} t{N0,} end{N0,}'); end;

    [Test] procedure B_NBS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_NBS.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_NBT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_NBT.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_NBF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_NBF.SetValue('X1'); Cl(P, 'p{N0,} x{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure B_NAS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_NAS.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_NAT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_NAT.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_NAF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_NAF.SetValue('X1'); Cl(P, 'p{N0,} x{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure B_OBS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_OBS.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} v{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_OBT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_OBT.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} v{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_OBF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_OBF.SetValue('X1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure B_OAS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_OAS.SetValue('X1'); Cl(P, 'p{N0,} v{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_OAT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_OAT.SetValue('X1'); Cl(P, 'p{N0,} v{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure B_OAF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.Info.P_OAF.SetValue('X1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} end{N0,}'); end;

    [Test] procedure C_NBS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_NBS.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_NBT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_NBT.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_NBF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_NBF.SetValue('X1'); Cl(P, 'p{N0,} x{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure C_NAS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_NAS.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_NAT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_NAT.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_NAF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_NAF.SetValue('X1'); Cl(P, 'p{N0,} x{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure C_OBS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_OBS.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} v{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_OBT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_OBT.SetValue('X1'); Cl(P, 'p{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} v{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_OBF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_OBF.SetValue('X1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} end{N0,}'); end;
    [Test] procedure C_OAS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_OAS.SetValue('X1'); Cl(P, 'p{N0,} v{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_OAT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_OAT.SetValue('X1'); Cl(P, 'p{N0,} v{N0,} p.mod[1,N1>N1,>X1] r.mod[1,N1,X1] x{N1,X1} t{N1,X1} end{N1,X1}'); end;
    [Test] procedure C_OAF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.Info.P_OAF.SetValue('X1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} end{N0,}'); end;

    [Test] procedure H_NBS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_NBS.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_NBT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_NBT.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_NBF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_NBF.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_NAS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_NAS.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_NAT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_NAT.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_NAF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_NAF.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_OBS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_OBS.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_OBT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_OBT.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_OBF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_OBF.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_OAS() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_OAS.SetValue('S1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_OAT() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_OAT.SetValue('S1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure H_OAF() var P: TestPage "RPM XS Host"; begin Create(P, false); Pend(P); P.H_OAF.SetValue('S1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;

    [Test] procedure K_NBS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_NBS.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_NBT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_NBT.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_NBF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_NBF.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_NAS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_NAS.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_NAT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_NAT.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_NAF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_NAF.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_OBS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_OBS.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_OBT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_OBT.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_OBF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_OBF.SetValue('S1'); Cl(P, 'p{N0,} x{N0,} v{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_OAS() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_OAS.SetValue('S1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_OAT() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_OAT.SetValue('S1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;
    [Test] procedure K_OAF() var P: TestPage "RPM XS Host"; begin Create(P, true); Pend(P); P.H_OAF.SetValue('S1'); Cl(P, 'p{N0,} v{N0,} x{N0,} t{N0,} t.mod[S1] end{N0,}'); end;

    [TryFunction]
    local procedure CloseLauncher()
    begin
        L.Close();
    end;

    local procedure Create(var P: TestPage "RPM XS Host"; Blank: Boolean)
    var
        D: Record "RPM XS Doc";
        R: Record "RPM XS Row";
    begin
        if CloseLauncher() then;
        D.DeleteAll();
        R.DeleteAll();
        if not Blank then
            R.PartKey := 'P1';
        R.Name := 'N0';
        R."Line No." := 1;
        R.Insert();
        R."Line No." := 2;
        R.Insert();
        Log.Reset(Blank);
        L.OpenEdit();
        P.Trap();
        L.NewHost.Invoke();
    end;

    local procedure Pend(var P: TestPage "RPM XS Host")
    begin
        P.Info.Name.SetValue('N1');
        Log.Row('p');
    end;

    local procedure Cl(var P: TestPage "RPM XS Host"; Expected: Text)
    begin
        Log.Row('t');
        P.Close();
        Log.Row('end');
        Assert.AreEqual(Expected + ' ', Log.Get(), 'log');
    end;
}
