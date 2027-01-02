// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: own objects 87246-87259 (ETB ...)
// Probe: from al-runner issues 8230 and 6924 (an outside reporter's suite). Neighbors of EnumBlankCaptionTextAtoms.al.
// Area: TestPage.Filter.SetFilter on an Enum or Option field, then GetFilter and a walk with First()/Next(), on a Worksheet over a
//   temporary table (filled by an action), a List, a Card and a ListPart.
// G1: a member with an EMPTY caption and a normal name (fields A, B, C, OA, OB, OC).
// G2: a member whose caption contains "||" (fields D, DE).
// G3: successive SetFilter calls on one page instance, with and without a filter on a Boolean field first.
// G4: a "=" part that is not the first part, and the filter the page triggers see (field E).
// Each expected text holds one entry per filter text, in the order of the calls in the test ("~n" or "|field text"):
//   gf = GetFilter after SetFilter, rows = the ids shown (ids 1-8), err = the error of SetFilter,
//   set{...} = the distinct "trigger g<FilterGroup> [Rec.GetFilter]" readings during SetFilter (F, N, A = OnFindRecord, OnNextRecord,
//   OnAfterGetRecord).
// local object: the captions, triggers and page shapes are what the test checks.

enum 87246 "ETB Kind A"
{
    value(0; Unspecified) { Caption = ''; }
    value(1; Open) { Caption = 'Open'; }
    value(2; Released) { Caption = 'Released'; }
}
enum 87247 "ETB Kind B"
{
    value(0; Unspecified) { Caption = ''; }
    value(1; Blank) { Caption = ' '; }
    value(2; Open) { Caption = 'Open'; }
    value(3; Released) { Caption = 'Released'; }
}
enum 87248 "ETB Kind C"
{
    value(0; Open) { Caption = 'Open'; }
    value(1; Unspecified) { Caption = ''; }
    value(2; Released) { Caption = 'Released'; }
}
enum 87249 "ETB Kind D"
{
    value(0; Quote) { Caption = 'Quote'; }
    value(1; Pipes) { Caption = 'A||B'; }
    value(2; Released) { Caption = 'Released'; }
}
enum 87250 "ETB Kind DE"
{
    value(0; Unspecified) { Caption = ''; }
    value(1; Pipes) { Caption = 'A||B'; }
    value(2; Released) { Caption = 'Released'; }
}
enum 87251 "ETB Kind E"
{
    value(0; Open) { Caption = 'Open'; }
    value(1; Closed) { Caption = 'Closed'; }
    value(2; Released) { Caption = 'Released'; }
}
enum 87252 "ETB Kind EB"
{
    value(0; " ") { Caption = ' '; }
    value(1; Open) { Caption = 'Open'; }
    value(2; Released) { Caption = 'Released'; }
    value(3; Pending) { Caption = 'Pending Approval'; }
}
enum 87253 "ETB Kind EC"
{
    value(0; " ") { Caption = ''; }
    value(1; Open) { Caption = 'Open'; }
    value(2; Released) { Caption = 'Released'; }
    value(3; Pending) { Caption = 'Pending Approval'; }
}
table 87246 "ETB Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; IsHist; Boolean) { }
        field(3; A; Enum "ETB Kind A") { }
        field(4; B; Enum "ETB Kind B") { }
        field(5; C; Enum "ETB Kind C") { }
        field(6; D; Enum "ETB Kind D") { }
        field(7; DE; Enum "ETB Kind DE") { }
        field(8; E; Enum "ETB Kind E") { }
        field(9; EB; Enum "ETB Kind EB") { }
        field(10; EC; Enum "ETB Kind EC") { }
        field(11; OA; Option) { OptionMembers = Unspecified,Open,Released; OptionCaption = ',Open,Released'; }
        field(12; OB; Option) { OptionMembers = Unspecified,Blank,Open,Released; OptionCaption = ', ,Open,Released'; }
        field(13; OC; Option) { OptionMembers = Open,Unspecified,Released; OptionCaption = 'Open,,Released'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
    procedure Fill()
    var
        I: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for I := 1 to 8 do begin
            Rec.Init();
            Rec.Id := I;
            Rec.A := "ETB Kind A".FromInteger((I - 1) mod 3);
            Rec.B := "ETB Kind B".FromInteger((I - 1) mod 4);
            Rec.C := "ETB Kind C".FromInteger((I - 1) mod 3);
            Rec.D := "ETB Kind D".FromInteger((I - 1) mod 3);
            Rec.DE := "ETB Kind DE".FromInteger((I - 1) mod 3);
            Rec.E := "ETB Kind E".FromInteger((I - 1) mod 3);
            Rec.EB := "ETB Kind EB".FromInteger((I - 1) mod 4);
            Rec.EC := "ETB Kind EC".FromInteger((I - 1) mod 4);
            Rec.OA := (I - 1) mod 3;
            Rec.OB := (I - 1) mod 4;
            Rec.OC := (I - 1) mod 3;
            Rec.Insert();
        end;
    end;
}
codeunit 87246 "ETB Log"
{
    SingleInstance = true;
    var
        L: List of [Text];
    procedure Clear_()
    begin
        Clear(L);
    end;
    procedure Add(T: Text)
    begin
        if not L.Contains(T) then L.Add(T);
    end;
    procedure Get() R: Text
    var
        T: Text;
    begin
        foreach T in L do R += T + ';';
    end;
}
page 87246 "ETB LD"
{
    PageType = List;
    SourceTable = "ETB Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
}
page 87247 "ETB WT"
{
    PageType = Worksheet;
    SourceTable = "ETB Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(FillRows) { ApplicationArea = All; trigger OnAction() begin Rec.Fill(); if Rec.FindFirst() then; CurrPage.Update(false); end; } } }
}
page 87248 "ETB Card"
{
    PageType = Card;
    SourceTable = "ETB Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
}
page 87249 "ETB Part"
{
    PageType = ListPart;
    SourceTable = "ETB Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
}
page 87250 "ETB TW"
{
    PageType = Worksheet;
    SourceTable = "ETB Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(FillRows) { ApplicationArea = All; trigger OnAction() begin Rec.Fill(); if Rec.FindFirst() then; CurrPage.Update(false); end; } } }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add(StrSubstNo('F g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
        exit(Rec.Find(Which));
    end;
    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add(StrSubstNo('N g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
        exit(Rec.Next(Steps));
    end;
    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('A g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
    end;
    var
        Log: Codeunit "ETB Log";
}
page 87251 "ETB LT"
{
    PageType = List;
    SourceTable = "ETB Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add(StrSubstNo('F g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
        exit(Rec.Find(Which));
    end;
    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add(StrSubstNo('N g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
        exit(Rec.Next(Steps));
    end;
    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('A g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
    end;
    var
        Log: Codeunit "ETB Log";
}
page 87252 "ETB LF"
{
    PageType = List;
    SourceTable = "ETB Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add(StrSubstNo('F g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
        exit(Rec.Find(Which));
    end;
    var
        Log: Codeunit "ETB Log";
}
page 87253 "ETB LA"
{
    PageType = List;
    SourceTable = "ETB Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('A g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
    end;
    var
        Log: Codeunit "ETB Log";
}
page 87254 "ETB PartT"
{
    PageType = ListPart;
    SourceTable = "ETB Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(IsHist; Rec.IsHist) { ApplicationArea = All; }
                field(A; Rec.A) { ApplicationArea = All; }
                field(B; Rec.B) { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(D; Rec.D) { ApplicationArea = All; }
                field(DE; Rec.DE) { ApplicationArea = All; }
                field(E; Rec.E) { ApplicationArea = All; }
                field(EB; Rec.EB) { ApplicationArea = All; }
                field(EC; Rec.EC) { ApplicationArea = All; }
                field(OA; Rec.OA) { ApplicationArea = All; }
                field(OB; Rec.OB) { ApplicationArea = All; }
                field(OC; Rec.OC) { ApplicationArea = All; }
            }
        }
    }
    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add(StrSubstNo('F g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
        exit(Rec.Find(Which));
    end;
    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.Add(StrSubstNo('N g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
        exit(Rec.Next(Steps));
    end;
    trigger OnAfterGetRecord()
    begin
        Log.Add(StrSubstNo('A g%1 [%2]', Rec.FilterGroup(), Rec.GetFilter(E)));
    end;
    var
        Log: Codeunit "ETB Log";
}
page 87255 "ETB Host"
{
    PageType = Card;
    ApplicationArea = All;
    layout { area(Content) { part(Lines; "ETB Part") { ApplicationArea = All; } } }
}
page 87256 "ETB HostT"
{
    PageType = Card;
    ApplicationArea = All;
    layout { area(Content) { part(Lines; "ETB PartT") { ApplicationArea = All; } } }
}
codeunit 87247 "ETB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "ETB Log";

    // The message without the list of the options that follows "is not an option."
    local procedure ErrText(): Text
    var
        E: Text;
        P: Integer;
    begin
        E := GetLastErrorText();
        P := StrPos(E, ' is not an option.');
        if P > 0 then
            exit(CopyStr(E, 1, P + StrLen(' is not an option.') - 1));
        exit(E);
    end;

    local procedure Rows()
    var
        L: Record "ETB Line";
    begin
        L.Fill();
        Commit();
    end;

    [TryFunction]
    local procedure Set_LD(var P: TestPage "ETB LD"; F: Text; T: Text)
    begin
        case F of
            'A': P.Filter.SetFilter(A, T);
            'B': P.Filter.SetFilter(B, T);
            'C': P.Filter.SetFilter(C, T);
            'D': P.Filter.SetFilter(D, T);
            'DE': P.Filter.SetFilter(DE, T);
            'E': P.Filter.SetFilter(E, T);
            'EB': P.Filter.SetFilter(EB, T);
            'EC': P.Filter.SetFilter(EC, T);
            'OA': P.Filter.SetFilter(OA, T);
            'OB': P.Filter.SetFilter(OB, T);
            'OC': P.Filter.SetFilter(OC, T);
            'IsHist': P.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_LD(var P: TestPage "ETB LD"; F: Text): Text
    begin
        case F of
            'A': exit(P.Filter.GetFilter(A));
            'B': exit(P.Filter.GetFilter(B));
            'C': exit(P.Filter.GetFilter(C));
            'D': exit(P.Filter.GetFilter(D));
            'DE': exit(P.Filter.GetFilter(DE));
            'E': exit(P.Filter.GetFilter(E));
            'EB': exit(P.Filter.GetFilter(EB));
            'EC': exit(P.Filter.GetFilter(EC));
            'OA': exit(P.Filter.GetFilter(OA));
            'OB': exit(P.Filter.GetFilter(OB));
            'OC': exit(P.Filter.GetFilter(OC));
            'IsHist': exit(P.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_LD(var P: TestPage "ETB LD") R: Text
    var
        I: Integer;
    begin
        if P.First() then
            repeat
                if P.IdCtl.Value() <> '0' then
                    R += P.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Next());
    end;

    local procedure Open_LD(var P: TestPage "ETB LD")
    begin
        Rows();
        P.OpenEdit();
    end;

    local procedure Cell_LD(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB LD";
    begin
        Open_LD(P);
        Log.Clear_();
        asserterror begin
            if Set_LD(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_LD(P, F) + ']';
            R += ' rows=' + Walk_LD(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_LD(var P: TestPage "ETB LD"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_LD(P, F, T) then begin
            R += ' gf=[' + Get_LD(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_LD(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_WT(var P: TestPage "ETB WT"; F: Text; T: Text)
    begin
        case F of
            'A': P.Filter.SetFilter(A, T);
            'B': P.Filter.SetFilter(B, T);
            'C': P.Filter.SetFilter(C, T);
            'D': P.Filter.SetFilter(D, T);
            'DE': P.Filter.SetFilter(DE, T);
            'E': P.Filter.SetFilter(E, T);
            'EB': P.Filter.SetFilter(EB, T);
            'EC': P.Filter.SetFilter(EC, T);
            'OA': P.Filter.SetFilter(OA, T);
            'OB': P.Filter.SetFilter(OB, T);
            'OC': P.Filter.SetFilter(OC, T);
            'IsHist': P.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_WT(var P: TestPage "ETB WT"; F: Text): Text
    begin
        case F of
            'A': exit(P.Filter.GetFilter(A));
            'B': exit(P.Filter.GetFilter(B));
            'C': exit(P.Filter.GetFilter(C));
            'D': exit(P.Filter.GetFilter(D));
            'DE': exit(P.Filter.GetFilter(DE));
            'E': exit(P.Filter.GetFilter(E));
            'EB': exit(P.Filter.GetFilter(EB));
            'EC': exit(P.Filter.GetFilter(EC));
            'OA': exit(P.Filter.GetFilter(OA));
            'OB': exit(P.Filter.GetFilter(OB));
            'OC': exit(P.Filter.GetFilter(OC));
            'IsHist': exit(P.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_WT(var P: TestPage "ETB WT") R: Text
    var
        I: Integer;
    begin
        if P.First() then
            repeat
                if P.IdCtl.Value() <> '0' then
                    R += P.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Next());
    end;

    local procedure Open_WT(var P: TestPage "ETB WT")
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
    end;

    local procedure Cell_WT(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB WT";
    begin
        Open_WT(P);
        Log.Clear_();
        asserterror begin
            if Set_WT(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_WT(P, F) + ']';
            R += ' rows=' + Walk_WT(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_WT(var P: TestPage "ETB WT"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_WT(P, F, T) then begin
            R += ' gf=[' + Get_WT(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_WT(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_CD(var P: TestPage "ETB Card"; F: Text; T: Text)
    begin
        case F of
            'A': P.Filter.SetFilter(A, T);
            'B': P.Filter.SetFilter(B, T);
            'C': P.Filter.SetFilter(C, T);
            'D': P.Filter.SetFilter(D, T);
            'DE': P.Filter.SetFilter(DE, T);
            'E': P.Filter.SetFilter(E, T);
            'EB': P.Filter.SetFilter(EB, T);
            'EC': P.Filter.SetFilter(EC, T);
            'OA': P.Filter.SetFilter(OA, T);
            'OB': P.Filter.SetFilter(OB, T);
            'OC': P.Filter.SetFilter(OC, T);
            'IsHist': P.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_CD(var P: TestPage "ETB Card"; F: Text): Text
    begin
        case F of
            'A': exit(P.Filter.GetFilter(A));
            'B': exit(P.Filter.GetFilter(B));
            'C': exit(P.Filter.GetFilter(C));
            'D': exit(P.Filter.GetFilter(D));
            'DE': exit(P.Filter.GetFilter(DE));
            'E': exit(P.Filter.GetFilter(E));
            'EB': exit(P.Filter.GetFilter(EB));
            'EC': exit(P.Filter.GetFilter(EC));
            'OA': exit(P.Filter.GetFilter(OA));
            'OB': exit(P.Filter.GetFilter(OB));
            'OC': exit(P.Filter.GetFilter(OC));
            'IsHist': exit(P.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_CD(var P: TestPage "ETB Card") R: Text
    var
        I: Integer;
    begin
        if P.First() then
            repeat
                if P.IdCtl.Value() <> '0' then
                    R += P.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Next());
    end;

    local procedure Open_CD(var P: TestPage "ETB Card")
    begin
        Rows();
        P.OpenEdit();
    end;

    local procedure Cell_CD(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB Card";
    begin
        Open_CD(P);
        Log.Clear_();
        asserterror begin
            if Set_CD(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_CD(P, F) + ']';
            R += ' rows=' + Walk_CD(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_CD(var P: TestPage "ETB Card"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_CD(P, F, T) then begin
            R += ' gf=[' + Get_CD(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_CD(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_PT(var P: TestPage "ETB Host"; F: Text; T: Text)
    begin
        case F of
            'A': P.Lines.Filter.SetFilter(A, T);
            'B': P.Lines.Filter.SetFilter(B, T);
            'C': P.Lines.Filter.SetFilter(C, T);
            'D': P.Lines.Filter.SetFilter(D, T);
            'DE': P.Lines.Filter.SetFilter(DE, T);
            'E': P.Lines.Filter.SetFilter(E, T);
            'EB': P.Lines.Filter.SetFilter(EB, T);
            'EC': P.Lines.Filter.SetFilter(EC, T);
            'OA': P.Lines.Filter.SetFilter(OA, T);
            'OB': P.Lines.Filter.SetFilter(OB, T);
            'OC': P.Lines.Filter.SetFilter(OC, T);
            'IsHist': P.Lines.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_PT(var P: TestPage "ETB Host"; F: Text): Text
    begin
        case F of
            'A': exit(P.Lines.Filter.GetFilter(A));
            'B': exit(P.Lines.Filter.GetFilter(B));
            'C': exit(P.Lines.Filter.GetFilter(C));
            'D': exit(P.Lines.Filter.GetFilter(D));
            'DE': exit(P.Lines.Filter.GetFilter(DE));
            'E': exit(P.Lines.Filter.GetFilter(E));
            'EB': exit(P.Lines.Filter.GetFilter(EB));
            'EC': exit(P.Lines.Filter.GetFilter(EC));
            'OA': exit(P.Lines.Filter.GetFilter(OA));
            'OB': exit(P.Lines.Filter.GetFilter(OB));
            'OC': exit(P.Lines.Filter.GetFilter(OC));
            'IsHist': exit(P.Lines.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_PT(var P: TestPage "ETB Host") R: Text
    var
        I: Integer;
    begin
        if P.Lines.First() then
            repeat
                if P.Lines.IdCtl.Value() <> '0' then
                    R += P.Lines.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Lines.Next());
    end;

    local procedure Open_PT(var P: TestPage "ETB Host")
    begin
        Rows();
        P.OpenEdit();
    end;

    local procedure Cell_PT(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB Host";
    begin
        Open_PT(P);
        Log.Clear_();
        asserterror begin
            if Set_PT(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_PT(P, F) + ']';
            R += ' rows=' + Walk_PT(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_PT(var P: TestPage "ETB Host"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_PT(P, F, T) then begin
            R += ' gf=[' + Get_PT(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_PT(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_TW(var P: TestPage "ETB TW"; F: Text; T: Text)
    begin
        case F of
            'A': P.Filter.SetFilter(A, T);
            'B': P.Filter.SetFilter(B, T);
            'C': P.Filter.SetFilter(C, T);
            'D': P.Filter.SetFilter(D, T);
            'DE': P.Filter.SetFilter(DE, T);
            'E': P.Filter.SetFilter(E, T);
            'EB': P.Filter.SetFilter(EB, T);
            'EC': P.Filter.SetFilter(EC, T);
            'OA': P.Filter.SetFilter(OA, T);
            'OB': P.Filter.SetFilter(OB, T);
            'OC': P.Filter.SetFilter(OC, T);
            'IsHist': P.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_TW(var P: TestPage "ETB TW"; F: Text): Text
    begin
        case F of
            'A': exit(P.Filter.GetFilter(A));
            'B': exit(P.Filter.GetFilter(B));
            'C': exit(P.Filter.GetFilter(C));
            'D': exit(P.Filter.GetFilter(D));
            'DE': exit(P.Filter.GetFilter(DE));
            'E': exit(P.Filter.GetFilter(E));
            'EB': exit(P.Filter.GetFilter(EB));
            'EC': exit(P.Filter.GetFilter(EC));
            'OA': exit(P.Filter.GetFilter(OA));
            'OB': exit(P.Filter.GetFilter(OB));
            'OC': exit(P.Filter.GetFilter(OC));
            'IsHist': exit(P.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_TW(var P: TestPage "ETB TW") R: Text
    var
        I: Integer;
    begin
        if P.First() then
            repeat
                if P.IdCtl.Value() <> '0' then
                    R += P.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Next());
    end;

    local procedure Open_TW(var P: TestPage "ETB TW")
    begin
        P.OpenEdit();
        P.FillRows.Invoke();
    end;

    local procedure Cell_TW(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB TW";
    begin
        Open_TW(P);
        Log.Clear_();
        asserterror begin
            if Set_TW(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_TW(P, F) + ']';
            R += ' rows=' + Walk_TW(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_TW(var P: TestPage "ETB TW"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_TW(P, F, T) then begin
            R += ' gf=[' + Get_TW(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_TW(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_LT(var P: TestPage "ETB LT"; F: Text; T: Text)
    begin
        case F of
            'A': P.Filter.SetFilter(A, T);
            'B': P.Filter.SetFilter(B, T);
            'C': P.Filter.SetFilter(C, T);
            'D': P.Filter.SetFilter(D, T);
            'DE': P.Filter.SetFilter(DE, T);
            'E': P.Filter.SetFilter(E, T);
            'EB': P.Filter.SetFilter(EB, T);
            'EC': P.Filter.SetFilter(EC, T);
            'OA': P.Filter.SetFilter(OA, T);
            'OB': P.Filter.SetFilter(OB, T);
            'OC': P.Filter.SetFilter(OC, T);
            'IsHist': P.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_LT(var P: TestPage "ETB LT"; F: Text): Text
    begin
        case F of
            'A': exit(P.Filter.GetFilter(A));
            'B': exit(P.Filter.GetFilter(B));
            'C': exit(P.Filter.GetFilter(C));
            'D': exit(P.Filter.GetFilter(D));
            'DE': exit(P.Filter.GetFilter(DE));
            'E': exit(P.Filter.GetFilter(E));
            'EB': exit(P.Filter.GetFilter(EB));
            'EC': exit(P.Filter.GetFilter(EC));
            'OA': exit(P.Filter.GetFilter(OA));
            'OB': exit(P.Filter.GetFilter(OB));
            'OC': exit(P.Filter.GetFilter(OC));
            'IsHist': exit(P.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_LT(var P: TestPage "ETB LT") R: Text
    var
        I: Integer;
    begin
        if P.First() then
            repeat
                if P.IdCtl.Value() <> '0' then
                    R += P.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Next());
    end;

    local procedure Open_LT(var P: TestPage "ETB LT")
    begin
        Rows();
        P.OpenEdit();
    end;

    local procedure Cell_LT(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB LT";
    begin
        Open_LT(P);
        Log.Clear_();
        asserterror begin
            if Set_LT(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_LT(P, F) + ']';
            R += ' rows=' + Walk_LT(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_LT(var P: TestPage "ETB LT"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_LT(P, F, T) then begin
            R += ' gf=[' + Get_LT(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_LT(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_LF(var P: TestPage "ETB LF"; F: Text; T: Text)
    begin
        case F of
            'A': P.Filter.SetFilter(A, T);
            'B': P.Filter.SetFilter(B, T);
            'C': P.Filter.SetFilter(C, T);
            'D': P.Filter.SetFilter(D, T);
            'DE': P.Filter.SetFilter(DE, T);
            'E': P.Filter.SetFilter(E, T);
            'EB': P.Filter.SetFilter(EB, T);
            'EC': P.Filter.SetFilter(EC, T);
            'OA': P.Filter.SetFilter(OA, T);
            'OB': P.Filter.SetFilter(OB, T);
            'OC': P.Filter.SetFilter(OC, T);
            'IsHist': P.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_LF(var P: TestPage "ETB LF"; F: Text): Text
    begin
        case F of
            'A': exit(P.Filter.GetFilter(A));
            'B': exit(P.Filter.GetFilter(B));
            'C': exit(P.Filter.GetFilter(C));
            'D': exit(P.Filter.GetFilter(D));
            'DE': exit(P.Filter.GetFilter(DE));
            'E': exit(P.Filter.GetFilter(E));
            'EB': exit(P.Filter.GetFilter(EB));
            'EC': exit(P.Filter.GetFilter(EC));
            'OA': exit(P.Filter.GetFilter(OA));
            'OB': exit(P.Filter.GetFilter(OB));
            'OC': exit(P.Filter.GetFilter(OC));
            'IsHist': exit(P.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_LF(var P: TestPage "ETB LF") R: Text
    var
        I: Integer;
    begin
        if P.First() then
            repeat
                if P.IdCtl.Value() <> '0' then
                    R += P.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Next());
    end;

    local procedure Open_LF(var P: TestPage "ETB LF")
    begin
        Rows();
        P.OpenEdit();
    end;

    local procedure Cell_LF(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB LF";
    begin
        Open_LF(P);
        Log.Clear_();
        asserterror begin
            if Set_LF(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_LF(P, F) + ']';
            R += ' rows=' + Walk_LF(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_LF(var P: TestPage "ETB LF"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_LF(P, F, T) then begin
            R += ' gf=[' + Get_LF(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_LF(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_LA(var P: TestPage "ETB LA"; F: Text; T: Text)
    begin
        case F of
            'A': P.Filter.SetFilter(A, T);
            'B': P.Filter.SetFilter(B, T);
            'C': P.Filter.SetFilter(C, T);
            'D': P.Filter.SetFilter(D, T);
            'DE': P.Filter.SetFilter(DE, T);
            'E': P.Filter.SetFilter(E, T);
            'EB': P.Filter.SetFilter(EB, T);
            'EC': P.Filter.SetFilter(EC, T);
            'OA': P.Filter.SetFilter(OA, T);
            'OB': P.Filter.SetFilter(OB, T);
            'OC': P.Filter.SetFilter(OC, T);
            'IsHist': P.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_LA(var P: TestPage "ETB LA"; F: Text): Text
    begin
        case F of
            'A': exit(P.Filter.GetFilter(A));
            'B': exit(P.Filter.GetFilter(B));
            'C': exit(P.Filter.GetFilter(C));
            'D': exit(P.Filter.GetFilter(D));
            'DE': exit(P.Filter.GetFilter(DE));
            'E': exit(P.Filter.GetFilter(E));
            'EB': exit(P.Filter.GetFilter(EB));
            'EC': exit(P.Filter.GetFilter(EC));
            'OA': exit(P.Filter.GetFilter(OA));
            'OB': exit(P.Filter.GetFilter(OB));
            'OC': exit(P.Filter.GetFilter(OC));
            'IsHist': exit(P.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_LA(var P: TestPage "ETB LA") R: Text
    var
        I: Integer;
    begin
        if P.First() then
            repeat
                if P.IdCtl.Value() <> '0' then
                    R += P.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Next());
    end;

    local procedure Open_LA(var P: TestPage "ETB LA")
    begin
        Rows();
        P.OpenEdit();
    end;

    local procedure Cell_LA(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB LA";
    begin
        Open_LA(P);
        Log.Clear_();
        asserterror begin
            if Set_LA(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_LA(P, F) + ']';
            R += ' rows=' + Walk_LA(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_LA(var P: TestPage "ETB LA"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_LA(P, F, T) then begin
            R += ' gf=[' + Get_LA(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_LA(P);
        end else
            R += ' err=' + ErrText();
    end;

    [TryFunction]
    local procedure Set_PG(var P: TestPage "ETB HostT"; F: Text; T: Text)
    begin
        case F of
            'A': P.Lines.Filter.SetFilter(A, T);
            'B': P.Lines.Filter.SetFilter(B, T);
            'C': P.Lines.Filter.SetFilter(C, T);
            'D': P.Lines.Filter.SetFilter(D, T);
            'DE': P.Lines.Filter.SetFilter(DE, T);
            'E': P.Lines.Filter.SetFilter(E, T);
            'EB': P.Lines.Filter.SetFilter(EB, T);
            'EC': P.Lines.Filter.SetFilter(EC, T);
            'OA': P.Lines.Filter.SetFilter(OA, T);
            'OB': P.Lines.Filter.SetFilter(OB, T);
            'OC': P.Lines.Filter.SetFilter(OC, T);
            'IsHist': P.Lines.Filter.SetFilter(IsHist, T);
        end;
    end;

    local procedure Get_PG(var P: TestPage "ETB HostT"; F: Text): Text
    begin
        case F of
            'A': exit(P.Lines.Filter.GetFilter(A));
            'B': exit(P.Lines.Filter.GetFilter(B));
            'C': exit(P.Lines.Filter.GetFilter(C));
            'D': exit(P.Lines.Filter.GetFilter(D));
            'DE': exit(P.Lines.Filter.GetFilter(DE));
            'E': exit(P.Lines.Filter.GetFilter(E));
            'EB': exit(P.Lines.Filter.GetFilter(EB));
            'EC': exit(P.Lines.Filter.GetFilter(EC));
            'OA': exit(P.Lines.Filter.GetFilter(OA));
            'OB': exit(P.Lines.Filter.GetFilter(OB));
            'OC': exit(P.Lines.Filter.GetFilter(OC));
            'IsHist': exit(P.Lines.Filter.GetFilter(IsHist));
        end;
    end;

    local procedure Walk_PG(var P: TestPage "ETB HostT") R: Text
    var
        I: Integer;
    begin
        if P.Lines.First() then
            repeat
                if P.Lines.IdCtl.Value() <> '0' then
                    R += P.Lines.IdCtl.Value() + ',';
                I += 1;
            until (I > 20) or (not P.Lines.Next());
    end;

    local procedure Open_PG(var P: TestPage "ETB HostT")
    begin
        Rows();
        P.OpenEdit();
    end;

    local procedure Cell_PG(F: Text; T: Text; Trace: Boolean) R: Text
    var
        P: TestPage "ETB HostT";
    begin
        Open_PG(P);
        Log.Clear_();
        asserterror begin
            if Set_PG(P, F, T) then Error('SETOK');
            Error(GetLastErrorText());
        end;
        if GetLastErrorText() = 'SETOK' then begin
            if Trace then R := ' set{' + Log.Get() + '}';
            Log.Clear_();
            R += ' gf=[' + Get_PG(P, F) + ']';
            R += ' rows=' + Walk_PG(P);
            if Trace then R += ' walk{' + Log.Get() + '}';
        end else
            R := ' err=' + ErrText();
        P.Close();
    end;

    local procedure Step_PG(var P: TestPage "ETB HostT"; F: Text; T: Text; DoWalk: Boolean) R: Text
    begin
        R := ' |' + F + ' ' + T + ' ->';
        if Set_PG(P, F, T) then begin
            R += ' gf=[' + Get_PG(P, F) + ']';
            if DoWalk then R += ' rows=' + Walk_PG(P);
        end else
            R += ' err=' + ErrText();
    end;

    [Test]
    procedure G1_A_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('A', 'Unspecified', false);
        R += ' ~1' + Cell_LD('A', 'unspecified', false);
        R += ' ~2' + Cell_LD('A', '''''', false);
        R += ' ~3' + Cell_LD('A', '<>''''', false);
        R += ' ~4' + Cell_LD('A', '', false);
        R += ' ~5' + Cell_LD('A', ' ', false);
        R += ' ~6' + Cell_LD('A', '=''''', false);
        R += ' ~7' + Cell_LD('A', 'Unspecified|Released', false);
        R += ' ~8' + Cell_LD('A', '<>Unspecified', false);
        R += ' ~9' + Cell_LD('A', 'Released|', false);
        R += ' ~10' + Cell_LD('A', '|Released', false);
        R += ' ~11' + Cell_LD('A', 'Open||Released', false);
        R += ' ~12' + Cell_LD('A', 'Released|''''', false);
        R += ' ~13' + Cell_LD('A', 'Nothing', false);
        R += ' ~14' + Cell_LD('A', 'Released', false);
        R += ' ~15' + Cell_LD('A', '0', false);
        R += ' ~16' + Cell_LD('A', '<>'' ''', false);
        R += ' ~17' + Cell_LD('A', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>0] rows=2,3,5,6,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~6 gf=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>0] rows=2,3,5,6,8, ~' +
            '9 gf=[Released|] rows=1,3,4,6,7, ~10 gf=[|Released] rows=1,3,4,6,7, ~11 gf=[Open||Released' +
            '] rows=1,2,3,4,5,6,7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf' +
            '=[Released] rows=3,6, ~15 gf=[] rows=1,4,7, ~16 gf=[<>0] rows=2,3,5,6,8, ~17 gf=[] rows=1,' +
            '2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_A_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('A', 'Unspecified', false);
        R += ' ~1' + Cell_WT('A', 'unspecified', false);
        R += ' ~2' + Cell_WT('A', '''''', false);
        R += ' ~3' + Cell_WT('A', '<>''''', false);
        R += ' ~4' + Cell_WT('A', '', false);
        R += ' ~5' + Cell_WT('A', ' ', false);
        R += ' ~6' + Cell_WT('A', '=''''', false);
        R += ' ~7' + Cell_WT('A', 'Unspecified|Released', false);
        R += ' ~8' + Cell_WT('A', '<>Unspecified', false);
        R += ' ~9' + Cell_WT('A', 'Released|', false);
        R += ' ~10' + Cell_WT('A', '|Released', false);
        R += ' ~11' + Cell_WT('A', 'Open||Released', false);
        R += ' ~12' + Cell_WT('A', 'Released|''''', false);
        R += ' ~13' + Cell_WT('A', 'Nothing', false);
        R += ' ~14' + Cell_WT('A', 'Released', false);
        R += ' ~15' + Cell_WT('A', '0', false);
        R += ' ~16' + Cell_WT('A', '<>'' ''', false);
        R += ' ~17' + Cell_WT('A', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>0] rows=2,3,5,6,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~6 gf=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>0] rows=2,3,5,6,8, ~' +
            '9 gf=[Released|] rows=1,3,4,6,7, ~10 gf=[|Released] rows=1,3,4,6,7, ~11 gf=[Open||Released' +
            '] rows=1,2,3,4,5,6,7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf' +
            '=[Released] rows=3,6, ~15 gf=[] rows=1,4,7, ~16 gf=[<>0] rows=2,3,5,6,8, ~17 gf=[] rows=1,' +
            '2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_A_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('A', 'Unspecified', false);
        R += ' ~1' + Cell_PT('A', 'unspecified', false);
        R += ' ~2' + Cell_PT('A', '''''', false);
        R += ' ~3' + Cell_PT('A', '<>''''', false);
        R += ' ~4' + Cell_PT('A', '', false);
        R += ' ~5' + Cell_PT('A', ' ', false);
        R += ' ~6' + Cell_PT('A', '=''''', false);
        R += ' ~7' + Cell_PT('A', 'Unspecified|Released', false);
        R += ' ~8' + Cell_PT('A', '<>Unspecified', false);
        R += ' ~9' + Cell_PT('A', 'Released|', false);
        R += ' ~10' + Cell_PT('A', '|Released', false);
        R += ' ~11' + Cell_PT('A', 'Open||Released', false);
        R += ' ~12' + Cell_PT('A', 'Released|''''', false);
        R += ' ~13' + Cell_PT('A', 'Nothing', false);
        R += ' ~14' + Cell_PT('A', 'Released', false);
        R += ' ~15' + Cell_PT('A', '0', false);
        R += ' ~16' + Cell_PT('A', '<>'' ''', false);
        R += ' ~17' + Cell_PT('A', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>0] rows=2,3,5,6,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~6 gf=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>0] rows=2,3,5,6,8, ~' +
            '9 gf=[Released|] rows=1,3,4,6,7, ~10 gf=[|Released] rows=1,3,4,6,7, ~11 gf=[Open||Released' +
            '] rows=1,2,3,4,5,6,7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf' +
            '=[Released] rows=3,6, ~15 gf=[] rows=1,4,7, ~16 gf=[<>0] rows=2,3,5,6,8, ~17 gf=[] rows=1,' +
            '2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_B_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('B', 'Unspecified', false);
        R += ' ~1' + Cell_LD('B', 'unspecified', false);
        R += ' ~2' + Cell_LD('B', '''''', false);
        R += ' ~3' + Cell_LD('B', '<>''''', false);
        R += ' ~4' + Cell_LD('B', '', false);
        R += ' ~5' + Cell_LD('B', ' ', false);
        R += ' ~6' + Cell_LD('B', '=''''', false);
        R += ' ~7' + Cell_LD('B', 'Unspecified|Released', false);
        R += ' ~8' + Cell_LD('B', '<>Unspecified', false);
        R += ' ~9' + Cell_LD('B', 'Released|', false);
        R += ' ~10' + Cell_LD('B', '|Released', false);
        R += ' ~11' + Cell_LD('B', 'Open||Released', false);
        R += ' ~12' + Cell_LD('B', 'Released|''''', false);
        R += ' ~13' + Cell_LD('B', 'Nothing', false);
        R += ' ~14' + Cell_LD('B', 'Released', false);
        R += ' ~15' + Cell_LD('B', '0', false);
        R += ' ~16' + Cell_LD('B', '<>'' ''', false);
        R += ' ~17' + Cell_LD('B', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>0] rows=2,3,4,6,7,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=['' ''] rows=2,6, ~6 g' +
            'f=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=4,8, ~8 gf=[<>0] rows=2,3,4,6,7,8, ~9 gf=' +
            '[Released|] rows=1,4,5,8, ~10 gf=[|Released] rows=1,4,5,8, ~11 gf=[Open||Released] rows=1,' +
            '3,4,5,7,8, ~12 gf=[Released] rows=4,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] r' +
            'ows=4,8, ~15 gf=[] rows=1,5, ~16 gf=[<>0] rows=2,3,4,6,7,8, ~17 gf=[] rows=1,2,3,4,5,6,7,8' +
            ',',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_B_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('B', 'Unspecified', false);
        R += ' ~1' + Cell_WT('B', 'unspecified', false);
        R += ' ~2' + Cell_WT('B', '''''', false);
        R += ' ~3' + Cell_WT('B', '<>''''', false);
        R += ' ~4' + Cell_WT('B', '', false);
        R += ' ~5' + Cell_WT('B', ' ', false);
        R += ' ~6' + Cell_WT('B', '=''''', false);
        R += ' ~7' + Cell_WT('B', 'Unspecified|Released', false);
        R += ' ~8' + Cell_WT('B', '<>Unspecified', false);
        R += ' ~9' + Cell_WT('B', 'Released|', false);
        R += ' ~10' + Cell_WT('B', '|Released', false);
        R += ' ~11' + Cell_WT('B', 'Open||Released', false);
        R += ' ~12' + Cell_WT('B', 'Released|''''', false);
        R += ' ~13' + Cell_WT('B', 'Nothing', false);
        R += ' ~14' + Cell_WT('B', 'Released', false);
        R += ' ~15' + Cell_WT('B', '0', false);
        R += ' ~16' + Cell_WT('B', '<>'' ''', false);
        R += ' ~17' + Cell_WT('B', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>0] rows=2,3,4,6,7,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=['' ''] rows=2,6, ~6 g' +
            'f=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=4,8, ~8 gf=[<>0] rows=2,3,4,6,7,8, ~9 gf=' +
            '[Released|] rows=1,4,5,8, ~10 gf=[|Released] rows=1,4,5,8, ~11 gf=[Open||Released] rows=1,' +
            '3,4,5,7,8, ~12 gf=[Released] rows=4,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] r' +
            'ows=4,8, ~15 gf=[] rows=1,5, ~16 gf=[<>0] rows=2,3,4,6,7,8, ~17 gf=[] rows=1,2,3,4,5,6,7,8' +
            ',',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_B_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('B', 'Unspecified', false);
        R += ' ~1' + Cell_PT('B', 'unspecified', false);
        R += ' ~2' + Cell_PT('B', '''''', false);
        R += ' ~3' + Cell_PT('B', '<>''''', false);
        R += ' ~4' + Cell_PT('B', '', false);
        R += ' ~5' + Cell_PT('B', ' ', false);
        R += ' ~6' + Cell_PT('B', '=''''', false);
        R += ' ~7' + Cell_PT('B', 'Unspecified|Released', false);
        R += ' ~8' + Cell_PT('B', '<>Unspecified', false);
        R += ' ~9' + Cell_PT('B', 'Released|', false);
        R += ' ~10' + Cell_PT('B', '|Released', false);
        R += ' ~11' + Cell_PT('B', 'Open||Released', false);
        R += ' ~12' + Cell_PT('B', 'Released|''''', false);
        R += ' ~13' + Cell_PT('B', 'Nothing', false);
        R += ' ~14' + Cell_PT('B', 'Released', false);
        R += ' ~15' + Cell_PT('B', '0', false);
        R += ' ~16' + Cell_PT('B', '<>'' ''', false);
        R += ' ~17' + Cell_PT('B', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>0] rows=2,3,4,6,7,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=['' ''] rows=2,6, ~6 g' +
            'f=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=4,8, ~8 gf=[<>0] rows=2,3,4,6,7,8, ~9 gf=' +
            '[Released|] rows=1,4,5,8, ~10 gf=[|Released] rows=1,4,5,8, ~11 gf=[Open||Released] rows=1,' +
            '3,4,5,7,8, ~12 gf=[Released] rows=4,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] r' +
            'ows=4,8, ~15 gf=[] rows=1,5, ~16 gf=[<>0] rows=2,3,4,6,7,8, ~17 gf=[] rows=1,2,3,4,5,6,7,8' +
            ',',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_C_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('C', 'Unspecified', false);
        R += ' ~1' + Cell_LD('C', 'unspecified', false);
        R += ' ~2' + Cell_LD('C', '''''', false);
        R += ' ~3' + Cell_LD('C', '<>''''', false);
        R += ' ~4' + Cell_LD('C', '', false);
        R += ' ~5' + Cell_LD('C', ' ', false);
        R += ' ~6' + Cell_LD('C', '=''''', false);
        R += ' ~7' + Cell_LD('C', 'Unspecified|Released', false);
        R += ' ~8' + Cell_LD('C', '<>Unspecified', false);
        R += ' ~9' + Cell_LD('C', 'Released|', false);
        R += ' ~10' + Cell_LD('C', '|Released', false);
        R += ' ~11' + Cell_LD('C', 'Open||Released', false);
        R += ' ~12' + Cell_LD('C', 'Released|''''', false);
        R += ' ~13' + Cell_LD('C', 'Nothing', false);
        R += ' ~14' + Cell_LD('C', 'Released', false);
        R += ' ~15' + Cell_LD('C', '0', false);
        R += ' ~16' + Cell_LD('C', '<>'' ''', false);
        R += ' ~17' + Cell_LD('C', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>1] rows=1,3,4,6,7, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~6 gf=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>1] rows=1,3,4,6,7, ~' +
            '9 gf=[Released|] rows=2,3,5,6,8, ~10 gf=[|Released] rows=2,3,5,6,8, ~11 gf=[Open||Released' +
            '] rows=1,2,3,4,5,6,7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf' +
            '=[Released] rows=3,6, ~15 gf=[Open] rows=1,4,7, ~16 gf=[<>1] rows=1,3,4,6,7, ~17 gf=[] row' +
            's=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_C_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('C', 'Unspecified', false);
        R += ' ~1' + Cell_WT('C', 'unspecified', false);
        R += ' ~2' + Cell_WT('C', '''''', false);
        R += ' ~3' + Cell_WT('C', '<>''''', false);
        R += ' ~4' + Cell_WT('C', '', false);
        R += ' ~5' + Cell_WT('C', ' ', false);
        R += ' ~6' + Cell_WT('C', '=''''', false);
        R += ' ~7' + Cell_WT('C', 'Unspecified|Released', false);
        R += ' ~8' + Cell_WT('C', '<>Unspecified', false);
        R += ' ~9' + Cell_WT('C', 'Released|', false);
        R += ' ~10' + Cell_WT('C', '|Released', false);
        R += ' ~11' + Cell_WT('C', 'Open||Released', false);
        R += ' ~12' + Cell_WT('C', 'Released|''''', false);
        R += ' ~13' + Cell_WT('C', 'Nothing', false);
        R += ' ~14' + Cell_WT('C', 'Released', false);
        R += ' ~15' + Cell_WT('C', '0', false);
        R += ' ~16' + Cell_WT('C', '<>'' ''', false);
        R += ' ~17' + Cell_WT('C', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>1] rows=1,3,4,6,7, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~6 gf=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>1] rows=1,3,4,6,7, ~' +
            '9 gf=[Released|] rows=2,3,5,6,8, ~10 gf=[|Released] rows=2,3,5,6,8, ~11 gf=[Open||Released' +
            '] rows=1,2,3,4,5,6,7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf' +
            '=[Released] rows=3,6, ~15 gf=[Open] rows=1,4,7, ~16 gf=[<>1] rows=1,3,4,6,7, ~17 gf=[] row' +
            's=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_C_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('C', 'Unspecified', false);
        R += ' ~1' + Cell_PT('C', 'unspecified', false);
        R += ' ~2' + Cell_PT('C', '''''', false);
        R += ' ~3' + Cell_PT('C', '<>''''', false);
        R += ' ~4' + Cell_PT('C', '', false);
        R += ' ~5' + Cell_PT('C', ' ', false);
        R += ' ~6' + Cell_PT('C', '=''''', false);
        R += ' ~7' + Cell_PT('C', 'Unspecified|Released', false);
        R += ' ~8' + Cell_PT('C', '<>Unspecified', false);
        R += ' ~9' + Cell_PT('C', 'Released|', false);
        R += ' ~10' + Cell_PT('C', '|Released', false);
        R += ' ~11' + Cell_PT('C', 'Open||Released', false);
        R += ' ~12' + Cell_PT('C', 'Released|''''', false);
        R += ' ~13' + Cell_PT('C', 'Nothing', false);
        R += ' ~14' + Cell_PT('C', 'Released', false);
        R += ' ~15' + Cell_PT('C', '0', false);
        R += ' ~16' + Cell_PT('C', '<>'' ''', false);
        R += ' ~17' + Cell_PT('C', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>1] rows=1,3,4,6,7, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~6 gf=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>1] rows=1,3,4,6,7, ~' +
            '9 gf=[Released|] rows=2,3,5,6,8, ~10 gf=[|Released] rows=2,3,5,6,8, ~11 gf=[Open||Released' +
            '] rows=1,2,3,4,5,6,7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf' +
            '=[Released] rows=3,6, ~15 gf=[Open] rows=1,4,7, ~16 gf=[<>1] rows=1,3,4,6,7, ~17 gf=[] row' +
            's=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OA_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('OA', 'Unspecified', false);
        R += ' ~1' + Cell_LD('OA', 'unspecified', false);
        R += ' ~2' + Cell_LD('OA', '''''', false);
        R += ' ~3' + Cell_LD('OA', '<>''''', false);
        R += ' ~4' + Cell_LD('OA', '', false);
        R += ' ~5' + Cell_LD('OA', ' ', false);
        R += ' ~6' + Cell_LD('OA', '=''''', false);
        R += ' ~7' + Cell_LD('OA', 'Unspecified|Released', false);
        R += ' ~8' + Cell_LD('OA', '<>Unspecified', false);
        R += ' ~9' + Cell_LD('OA', 'Released|', false);
        R += ' ~10' + Cell_LD('OA', '|Released', false);
        R += ' ~11' + Cell_LD('OA', 'Open||Released', false);
        R += ' ~12' + Cell_LD('OA', 'Released|''''', false);
        R += ' ~13' + Cell_LD('OA', 'Nothing', false);
        R += ' ~14' + Cell_LD('OA', 'Released', false);
        R += ' ~15' + Cell_LD('OA', '0', false);
        R += ' ~16' + Cell_LD('OA', '<>'' ''', false);
        R += ' ~17' + Cell_LD('OA', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 err=The filter "<>''''" is not valid for the OA field on the ETB Line table. '''' is not' +
            ' an option. ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf=[] rows=1,' +
            '2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>0] rows=2,3,5,6,8, ~9 gf=[Released|] ro' +
            'ws=1,3,4,6,7, ~10 gf=[|Released] rows=1,3,4,6,7, ~11 gf=[Open||Released] rows=1,2,3,4,5,6,' +
            '7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] rows=3,' +
            '6, ~15 gf=[] rows=1,4,7, ~16 err=The filter "<>'' ''" is not valid for the OA field on the E' +
            'TB Line table. '' '' is not an option. ~17 gf=[] rows=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OA_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('OA', 'Unspecified', false);
        R += ' ~1' + Cell_WT('OA', 'unspecified', false);
        R += ' ~2' + Cell_WT('OA', '''''', false);
        R += ' ~3' + Cell_WT('OA', '<>''''', false);
        R += ' ~4' + Cell_WT('OA', '', false);
        R += ' ~5' + Cell_WT('OA', ' ', false);
        R += ' ~6' + Cell_WT('OA', '=''''', false);
        R += ' ~7' + Cell_WT('OA', 'Unspecified|Released', false);
        R += ' ~8' + Cell_WT('OA', '<>Unspecified', false);
        R += ' ~9' + Cell_WT('OA', 'Released|', false);
        R += ' ~10' + Cell_WT('OA', '|Released', false);
        R += ' ~11' + Cell_WT('OA', 'Open||Released', false);
        R += ' ~12' + Cell_WT('OA', 'Released|''''', false);
        R += ' ~13' + Cell_WT('OA', 'Nothing', false);
        R += ' ~14' + Cell_WT('OA', 'Released', false);
        R += ' ~15' + Cell_WT('OA', '0', false);
        R += ' ~16' + Cell_WT('OA', '<>'' ''', false);
        R += ' ~17' + Cell_WT('OA', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 err=The filter "<>''''" is not valid for the OA field on the ETB Line table. '''' is not' +
            ' an option. ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf=[] rows=1,' +
            '2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>0] rows=2,3,5,6,8, ~9 gf=[Released|] ro' +
            'ws=1,3,4,6,7, ~10 gf=[|Released] rows=1,3,4,6,7, ~11 gf=[Open||Released] rows=1,2,3,4,5,6,' +
            '7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] rows=3,' +
            '6, ~15 gf=[] rows=1,4,7, ~16 err=The filter "<>'' ''" is not valid for the OA field on the E' +
            'TB Line table. '' '' is not an option. ~17 gf=[] rows=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OA_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('OA', 'Unspecified', false);
        R += ' ~1' + Cell_PT('OA', 'unspecified', false);
        R += ' ~2' + Cell_PT('OA', '''''', false);
        R += ' ~3' + Cell_PT('OA', '<>''''', false);
        R += ' ~4' + Cell_PT('OA', '', false);
        R += ' ~5' + Cell_PT('OA', ' ', false);
        R += ' ~6' + Cell_PT('OA', '=''''', false);
        R += ' ~7' + Cell_PT('OA', 'Unspecified|Released', false);
        R += ' ~8' + Cell_PT('OA', '<>Unspecified', false);
        R += ' ~9' + Cell_PT('OA', 'Released|', false);
        R += ' ~10' + Cell_PT('OA', '|Released', false);
        R += ' ~11' + Cell_PT('OA', 'Open||Released', false);
        R += ' ~12' + Cell_PT('OA', 'Released|''''', false);
        R += ' ~13' + Cell_PT('OA', 'Nothing', false);
        R += ' ~14' + Cell_PT('OA', 'Released', false);
        R += ' ~15' + Cell_PT('OA', '0', false);
        R += ' ~16' + Cell_PT('OA', '<>'' ''', false);
        R += ' ~17' + Cell_PT('OA', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 err=The filter "<>''''" is not valid for the OA field on the ETB Line table. '''' is not' +
            ' an option. ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf=[] rows=1,' +
            '2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>0] rows=2,3,5,6,8, ~9 gf=[Released|] ro' +
            'ws=1,3,4,6,7, ~10 gf=[|Released] rows=1,3,4,6,7, ~11 gf=[Open||Released] rows=1,2,3,4,5,6,' +
            '7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] rows=3,' +
            '6, ~15 gf=[] rows=1,4,7, ~16 err=The filter "<>'' ''" is not valid for the OA field on the E' +
            'TB Line table. '' '' is not an option. ~17 gf=[] rows=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OB_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('OB', 'Unspecified', false);
        R += ' ~1' + Cell_LD('OB', 'unspecified', false);
        R += ' ~2' + Cell_LD('OB', '''''', false);
        R += ' ~3' + Cell_LD('OB', '<>''''', false);
        R += ' ~4' + Cell_LD('OB', '', false);
        R += ' ~5' + Cell_LD('OB', ' ', false);
        R += ' ~6' + Cell_LD('OB', '=''''', false);
        R += ' ~7' + Cell_LD('OB', 'Unspecified|Released', false);
        R += ' ~8' + Cell_LD('OB', '<>Unspecified', false);
        R += ' ~9' + Cell_LD('OB', 'Released|', false);
        R += ' ~10' + Cell_LD('OB', '|Released', false);
        R += ' ~11' + Cell_LD('OB', 'Open||Released', false);
        R += ' ~12' + Cell_LD('OB', 'Released|''''', false);
        R += ' ~13' + Cell_LD('OB', 'Nothing', false);
        R += ' ~14' + Cell_LD('OB', 'Released', false);
        R += ' ~15' + Cell_LD('OB', '0', false);
        R += ' ~16' + Cell_LD('OB', '<>'' ''', false);
        R += ' ~17' + Cell_LD('OB', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>1] rows=1,3,4,5,7,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=['' ''] rows=2,6, ~6 g' +
            'f=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=4,8, ~8 gf=[<>0] rows=2,3,4,6,7,8, ~9 gf=' +
            '[Released|] rows=1,4,5,8, ~10 gf=[|Released] rows=1,4,5,8, ~11 gf=[Open||Released] rows=1,' +
            '3,4,5,7,8, ~12 gf=[Released] rows=4,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] r' +
            'ows=4,8, ~15 gf=[] rows=1,5, ~16 gf=[<>1] rows=1,3,4,5,7,8, ~17 gf=[] rows=1,2,3,4,5,6,7,8' +
            ',',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OB_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('OB', 'Unspecified', false);
        R += ' ~1' + Cell_WT('OB', 'unspecified', false);
        R += ' ~2' + Cell_WT('OB', '''''', false);
        R += ' ~3' + Cell_WT('OB', '<>''''', false);
        R += ' ~4' + Cell_WT('OB', '', false);
        R += ' ~5' + Cell_WT('OB', ' ', false);
        R += ' ~6' + Cell_WT('OB', '=''''', false);
        R += ' ~7' + Cell_WT('OB', 'Unspecified|Released', false);
        R += ' ~8' + Cell_WT('OB', '<>Unspecified', false);
        R += ' ~9' + Cell_WT('OB', 'Released|', false);
        R += ' ~10' + Cell_WT('OB', '|Released', false);
        R += ' ~11' + Cell_WT('OB', 'Open||Released', false);
        R += ' ~12' + Cell_WT('OB', 'Released|''''', false);
        R += ' ~13' + Cell_WT('OB', 'Nothing', false);
        R += ' ~14' + Cell_WT('OB', 'Released', false);
        R += ' ~15' + Cell_WT('OB', '0', false);
        R += ' ~16' + Cell_WT('OB', '<>'' ''', false);
        R += ' ~17' + Cell_WT('OB', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>1] rows=1,3,4,5,7,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=['' ''] rows=2,6, ~6 g' +
            'f=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=4,8, ~8 gf=[<>0] rows=2,3,4,6,7,8, ~9 gf=' +
            '[Released|] rows=1,4,5,8, ~10 gf=[|Released] rows=1,4,5,8, ~11 gf=[Open||Released] rows=1,' +
            '3,4,5,7,8, ~12 gf=[Released] rows=4,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] r' +
            'ows=4,8, ~15 gf=[] rows=1,5, ~16 gf=[<>1] rows=1,3,4,5,7,8, ~17 gf=[] rows=1,2,3,4,5,6,7,8' +
            ',',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OB_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('OB', 'Unspecified', false);
        R += ' ~1' + Cell_PT('OB', 'unspecified', false);
        R += ' ~2' + Cell_PT('OB', '''''', false);
        R += ' ~3' + Cell_PT('OB', '<>''''', false);
        R += ' ~4' + Cell_PT('OB', '', false);
        R += ' ~5' + Cell_PT('OB', ' ', false);
        R += ' ~6' + Cell_PT('OB', '=''''', false);
        R += ' ~7' + Cell_PT('OB', 'Unspecified|Released', false);
        R += ' ~8' + Cell_PT('OB', '<>Unspecified', false);
        R += ' ~9' + Cell_PT('OB', 'Released|', false);
        R += ' ~10' + Cell_PT('OB', '|Released', false);
        R += ' ~11' + Cell_PT('OB', 'Open||Released', false);
        R += ' ~12' + Cell_PT('OB', 'Released|''''', false);
        R += ' ~13' + Cell_PT('OB', 'Nothing', false);
        R += ' ~14' + Cell_PT('OB', 'Released', false);
        R += ' ~15' + Cell_PT('OB', '0', false);
        R += ' ~16' + Cell_PT('OB', '<>'' ''', false);
        R += ' ~17' + Cell_PT('OB', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 gf=[<>1] rows=1,3,4,5,7,8, ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=['' ''] rows=2,6, ~6 g' +
            'f=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[Released] rows=4,8, ~8 gf=[<>0] rows=2,3,4,6,7,8, ~9 gf=' +
            '[Released|] rows=1,4,5,8, ~10 gf=[|Released] rows=1,4,5,8, ~11 gf=[Open||Released] rows=1,' +
            '3,4,5,7,8, ~12 gf=[Released] rows=4,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] r' +
            'ows=4,8, ~15 gf=[] rows=1,5, ~16 gf=[<>1] rows=1,3,4,5,7,8, ~17 gf=[] rows=1,2,3,4,5,6,7,8' +
            ',',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OC_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('OC', 'Unspecified', false);
        R += ' ~1' + Cell_LD('OC', 'unspecified', false);
        R += ' ~2' + Cell_LD('OC', '''''', false);
        R += ' ~3' + Cell_LD('OC', '<>''''', false);
        R += ' ~4' + Cell_LD('OC', '', false);
        R += ' ~5' + Cell_LD('OC', ' ', false);
        R += ' ~6' + Cell_LD('OC', '=''''', false);
        R += ' ~7' + Cell_LD('OC', 'Unspecified|Released', false);
        R += ' ~8' + Cell_LD('OC', '<>Unspecified', false);
        R += ' ~9' + Cell_LD('OC', 'Released|', false);
        R += ' ~10' + Cell_LD('OC', '|Released', false);
        R += ' ~11' + Cell_LD('OC', 'Open||Released', false);
        R += ' ~12' + Cell_LD('OC', 'Released|''''', false);
        R += ' ~13' + Cell_LD('OC', 'Nothing', false);
        R += ' ~14' + Cell_LD('OC', 'Released', false);
        R += ' ~15' + Cell_LD('OC', '0', false);
        R += ' ~16' + Cell_LD('OC', '<>'' ''', false);
        R += ' ~17' + Cell_LD('OC', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 err=The filter "<>''''" is not valid for the OC field on the ETB Line table. '''' is not' +
            ' an option. ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf=[] rows=1,' +
            '2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>1] rows=1,3,4,6,7, ~9 gf=[Released|] ro' +
            'ws=2,3,5,6,8, ~10 gf=[|Released] rows=2,3,5,6,8, ~11 gf=[Open||Released] rows=1,2,3,4,5,6,' +
            '7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] rows=3,' +
            '6, ~15 gf=[Open] rows=1,4,7, ~16 err=The filter "<>'' ''" is not valid for the OC field on t' +
            'he ETB Line table. '' '' is not an option. ~17 gf=[] rows=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OC_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('OC', 'Unspecified', false);
        R += ' ~1' + Cell_WT('OC', 'unspecified', false);
        R += ' ~2' + Cell_WT('OC', '''''', false);
        R += ' ~3' + Cell_WT('OC', '<>''''', false);
        R += ' ~4' + Cell_WT('OC', '', false);
        R += ' ~5' + Cell_WT('OC', ' ', false);
        R += ' ~6' + Cell_WT('OC', '=''''', false);
        R += ' ~7' + Cell_WT('OC', 'Unspecified|Released', false);
        R += ' ~8' + Cell_WT('OC', '<>Unspecified', false);
        R += ' ~9' + Cell_WT('OC', 'Released|', false);
        R += ' ~10' + Cell_WT('OC', '|Released', false);
        R += ' ~11' + Cell_WT('OC', 'Open||Released', false);
        R += ' ~12' + Cell_WT('OC', 'Released|''''', false);
        R += ' ~13' + Cell_WT('OC', 'Nothing', false);
        R += ' ~14' + Cell_WT('OC', 'Released', false);
        R += ' ~15' + Cell_WT('OC', '0', false);
        R += ' ~16' + Cell_WT('OC', '<>'' ''', false);
        R += ' ~17' + Cell_WT('OC', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 err=The filter "<>''''" is not valid for the OC field on the ETB Line table. '''' is not' +
            ' an option. ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf=[] rows=1,' +
            '2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>1] rows=1,3,4,6,7, ~9 gf=[Released|] ro' +
            'ws=2,3,5,6,8, ~10 gf=[|Released] rows=2,3,5,6,8, ~11 gf=[Open||Released] rows=1,2,3,4,5,6,' +
            '7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] rows=3,' +
            '6, ~15 gf=[Open] rows=1,4,7, ~16 err=The filter "<>'' ''" is not valid for the OC field on t' +
            'he ETB Line table. '' '' is not an option. ~17 gf=[] rows=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G1_OC_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('OC', 'Unspecified', false);
        R += ' ~1' + Cell_PT('OC', 'unspecified', false);
        R += ' ~2' + Cell_PT('OC', '''''', false);
        R += ' ~3' + Cell_PT('OC', '<>''''', false);
        R += ' ~4' + Cell_PT('OC', '', false);
        R += ' ~5' + Cell_PT('OC', ' ', false);
        R += ' ~6' + Cell_PT('OC', '=''''', false);
        R += ' ~7' + Cell_PT('OC', 'Unspecified|Released', false);
        R += ' ~8' + Cell_PT('OC', '<>Unspecified', false);
        R += ' ~9' + Cell_PT('OC', 'Released|', false);
        R += ' ~10' + Cell_PT('OC', '|Released', false);
        R += ' ~11' + Cell_PT('OC', 'Open||Released', false);
        R += ' ~12' + Cell_PT('OC', 'Released|''''', false);
        R += ' ~13' + Cell_PT('OC', 'Nothing', false);
        R += ' ~14' + Cell_PT('OC', 'Released', false);
        R += ' ~15' + Cell_PT('OC', '0', false);
        R += ' ~16' + Cell_PT('OC', '<>'' ''', false);
        R += ' ~17' + Cell_PT('OC', ''' ''', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[] rows=1,2,3,4,5,6,7,8, ~2 gf=[] rows=1,2,3,4,5,6,7,' +
            '8, ~3 err=The filter "<>''''" is not valid for the OC field on the ETB Line table. '''' is not' +
            ' an option. ~4 gf=[] rows=1,2,3,4,5,6,7,8, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf=[] rows=1,' +
            '2,3,4,5,6,7,8, ~7 gf=[Released] rows=3,6, ~8 gf=[<>1] rows=1,3,4,6,7, ~9 gf=[Released|] ro' +
            'ws=2,3,5,6,8, ~10 gf=[|Released] rows=2,3,5,6,8, ~11 gf=[Open||Released] rows=1,2,3,4,5,6,' +
            '7,8, ~12 gf=[Released] rows=3,6, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[Released] rows=3,' +
            '6, ~15 gf=[Open] rows=1,4,7, ~16 err=The filter "<>'' ''" is not valid for the OC field on t' +
            'he ETB Line table. '' '' is not an option. ~17 gf=[] rows=1,2,3,4,5,6,7,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_D_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('D', '''A||B''', false);
        R += ' ~1' + Cell_LD('D', '<>''A||B''', false);
        R += ' ~2' + Cell_LD('D', '=''A||B''', false);
        R += ' ~3' + Cell_LD('D', '''A||B''|Released', false);
        R += ' ~4' + Cell_LD('D', 'Released|''A||B''', false);
        R += ' ~5' + Cell_LD('D', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_LD('D', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_LD('D', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_LD('D', '''A|B''', false);
        R += ' ~9' + Cell_LD('D', '''X||Y''', false);
        R += ' ~10' + Cell_LD('D', '<>''X||Y''', false);
        R += ' ~11' + Cell_LD('D', 'A||B', false);
        R += ' ~12' + Cell_LD('D', '''A||B''|', false);
        R += ' ~13' + Cell_LD('D', '''''|''A||B''', false);
        R += ' ~14' + Cell_LD('D', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,2,3,4,5,6,7,8, ' +
            '~3 gf=[Released] rows=3,6, ~4 gf=[Released] rows=3,6, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~10 err=The filter "<>''X||Y''" is not valid for the D field on th' +
            'e ETB Line table. ''X||Y'' is not an option. ~11 gf=[] rows=1,2,3,4,5,6,7,8, ~12 gf=[] rows=' +
            '1,2,3,4,5,6,7,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[<>1] rows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_D_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('D', '''A||B''', false);
        R += ' ~1' + Cell_WT('D', '<>''A||B''', false);
        R += ' ~2' + Cell_WT('D', '=''A||B''', false);
        R += ' ~3' + Cell_WT('D', '''A||B''|Released', false);
        R += ' ~4' + Cell_WT('D', 'Released|''A||B''', false);
        R += ' ~5' + Cell_WT('D', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_WT('D', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_WT('D', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_WT('D', '''A|B''', false);
        R += ' ~9' + Cell_WT('D', '''X||Y''', false);
        R += ' ~10' + Cell_WT('D', '<>''X||Y''', false);
        R += ' ~11' + Cell_WT('D', 'A||B', false);
        R += ' ~12' + Cell_WT('D', '''A||B''|', false);
        R += ' ~13' + Cell_WT('D', '''''|''A||B''', false);
        R += ' ~14' + Cell_WT('D', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,2,3,4,5,6,7,8, ' +
            '~3 gf=[Released] rows=3,6, ~4 gf=[Released] rows=3,6, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~10 err=The filter "<>''X||Y''" is not valid for the D field on th' +
            'e ETB Line table. ''X||Y'' is not an option. ~11 gf=[] rows=1,2,3,4,5,6,7,8, ~12 gf=[] rows=' +
            '1,2,3,4,5,6,7,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[<>1] rows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_D_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('D', '''A||B''', false);
        R += ' ~1' + Cell_PT('D', '<>''A||B''', false);
        R += ' ~2' + Cell_PT('D', '=''A||B''', false);
        R += ' ~3' + Cell_PT('D', '''A||B''|Released', false);
        R += ' ~4' + Cell_PT('D', 'Released|''A||B''', false);
        R += ' ~5' + Cell_PT('D', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_PT('D', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_PT('D', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_PT('D', '''A|B''', false);
        R += ' ~9' + Cell_PT('D', '''X||Y''', false);
        R += ' ~10' + Cell_PT('D', '<>''X||Y''', false);
        R += ' ~11' + Cell_PT('D', 'A||B', false);
        R += ' ~12' + Cell_PT('D', '''A||B''|', false);
        R += ' ~13' + Cell_PT('D', '''''|''A||B''', false);
        R += ' ~14' + Cell_PT('D', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,2,3,4,5,6,7,8, ' +
            '~3 gf=[Released] rows=3,6, ~4 gf=[Released] rows=3,6, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~10 err=The filter "<>''X||Y''" is not valid for the D field on th' +
            'e ETB Line table. ''X||Y'' is not an option. ~11 gf=[] rows=1,2,3,4,5,6,7,8, ~12 gf=[] rows=' +
            '1,2,3,4,5,6,7,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[<>1] rows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_D_CD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_CD('D', '''A||B''', false);
        R += ' ~1' + Cell_CD('D', '<>''A||B''', false);
        R += ' ~2' + Cell_CD('D', '=''A||B''', false);
        R += ' ~3' + Cell_CD('D', '''A||B''|Released', false);
        R += ' ~4' + Cell_CD('D', 'Released|''A||B''', false);
        R += ' ~5' + Cell_CD('D', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_CD('D', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_CD('D', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_CD('D', '''A|B''', false);
        R += ' ~9' + Cell_CD('D', '''X||Y''', false);
        R += ' ~10' + Cell_CD('D', '<>''X||Y''', false);
        R += ' ~11' + Cell_CD('D', 'A||B', false);
        R += ' ~12' + Cell_CD('D', '''A||B''|', false);
        R += ' ~13' + Cell_CD('D', '''''|''A||B''', false);
        R += ' ~14' + Cell_CD('D', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,2,3,4,5,6,7,8, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,2,3,4,5,6,7,8, ' +
            '~3 gf=[Released] rows=3,6, ~4 gf=[Released] rows=3,6, ~5 gf=[] rows=1,2,3,4,5,6,7,8, ~6 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf' +
            '=[] rows=1,2,3,4,5,6,7,8, ~10 err=The filter "<>''X||Y''" is not valid for the D field on th' +
            'e ETB Line table. ''X||Y'' is not an option. ~11 gf=[] rows=1,2,3,4,5,6,7,8, ~12 gf=[] rows=' +
            '1,2,3,4,5,6,7,8, ~13 gf=[] rows=1,2,3,4,5,6,7,8, ~14 gf=[<>1] rows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_DE_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('DE', '''A||B''', false);
        R += ' ~1' + Cell_LD('DE', '<>''A||B''', false);
        R += ' ~2' + Cell_LD('DE', '=''A||B''', false);
        R += ' ~3' + Cell_LD('DE', '''A||B''|Released', false);
        R += ' ~4' + Cell_LD('DE', 'Released|''A||B''', false);
        R += ' ~5' + Cell_LD('DE', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_LD('DE', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_LD('DE', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_LD('DE', '''A|B''', false);
        R += ' ~9' + Cell_LD('DE', '''X||Y''', false);
        R += ' ~10' + Cell_LD('DE', '<>''X||Y''', false);
        R += ' ~11' + Cell_LD('DE', 'A||B', false);
        R += ' ~12' + Cell_LD('DE', '''A||B''|', false);
        R += ' ~13' + Cell_LD('DE', '''''|''A||B''', false);
        R += ' ~14' + Cell_LD('DE', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,4,7, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,4,7, ~3 gf=[|Released] ro' +
            'ws=1,3,4,6,7, ~4 gf=[Released|] rows=1,3,4,6,7, ~5 gf=[|] rows=1,4,7, ~6 gf=[] rows=1,4,7,' +
            ' ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf=[] rows=1,4,7, ~10 err=T' +
            'he filter "<>''X||Y''" is not valid for the DE field on the ETB Line table. ''X||Y'' is not an' +
            ' option. ~11 gf=[] rows=1,4,7, ~12 gf=[|] rows=1,4,7, ~13 gf=[] rows=1,4,7, ~14 gf=[<>1] r' +
            'ows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_DE_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('DE', '''A||B''', false);
        R += ' ~1' + Cell_WT('DE', '<>''A||B''', false);
        R += ' ~2' + Cell_WT('DE', '=''A||B''', false);
        R += ' ~3' + Cell_WT('DE', '''A||B''|Released', false);
        R += ' ~4' + Cell_WT('DE', 'Released|''A||B''', false);
        R += ' ~5' + Cell_WT('DE', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_WT('DE', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_WT('DE', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_WT('DE', '''A|B''', false);
        R += ' ~9' + Cell_WT('DE', '''X||Y''', false);
        R += ' ~10' + Cell_WT('DE', '<>''X||Y''', false);
        R += ' ~11' + Cell_WT('DE', 'A||B', false);
        R += ' ~12' + Cell_WT('DE', '''A||B''|', false);
        R += ' ~13' + Cell_WT('DE', '''''|''A||B''', false);
        R += ' ~14' + Cell_WT('DE', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,4,7, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,4,7, ~3 gf=[|Released] ro' +
            'ws=1,3,4,6,7, ~4 gf=[Released|] rows=1,3,4,6,7, ~5 gf=[|] rows=1,4,7, ~6 gf=[] rows=1,4,7,' +
            ' ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf=[] rows=1,4,7, ~10 err=T' +
            'he filter "<>''X||Y''" is not valid for the DE field on the ETB Line table. ''X||Y'' is not an' +
            ' option. ~11 gf=[] rows=1,4,7, ~12 gf=[|] rows=1,4,7, ~13 gf=[] rows=1,4,7, ~14 gf=[<>1] r' +
            'ows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_DE_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('DE', '''A||B''', false);
        R += ' ~1' + Cell_PT('DE', '<>''A||B''', false);
        R += ' ~2' + Cell_PT('DE', '=''A||B''', false);
        R += ' ~3' + Cell_PT('DE', '''A||B''|Released', false);
        R += ' ~4' + Cell_PT('DE', 'Released|''A||B''', false);
        R += ' ~5' + Cell_PT('DE', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_PT('DE', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_PT('DE', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_PT('DE', '''A|B''', false);
        R += ' ~9' + Cell_PT('DE', '''X||Y''', false);
        R += ' ~10' + Cell_PT('DE', '<>''X||Y''', false);
        R += ' ~11' + Cell_PT('DE', 'A||B', false);
        R += ' ~12' + Cell_PT('DE', '''A||B''|', false);
        R += ' ~13' + Cell_PT('DE', '''''|''A||B''', false);
        R += ' ~14' + Cell_PT('DE', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,4,7, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,4,7, ~3 gf=[|Released] ro' +
            'ws=1,3,4,6,7, ~4 gf=[Released|] rows=1,3,4,6,7, ~5 gf=[|] rows=1,4,7, ~6 gf=[] rows=1,4,7,' +
            ' ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf=[] rows=1,4,7, ~10 err=T' +
            'he filter "<>''X||Y''" is not valid for the DE field on the ETB Line table. ''X||Y'' is not an' +
            ' option. ~11 gf=[] rows=1,4,7, ~12 gf=[|] rows=1,4,7, ~13 gf=[] rows=1,4,7, ~14 gf=[<>1] r' +
            'ows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G2_DE_CD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_CD('DE', '''A||B''', false);
        R += ' ~1' + Cell_CD('DE', '<>''A||B''', false);
        R += ' ~2' + Cell_CD('DE', '=''A||B''', false);
        R += ' ~3' + Cell_CD('DE', '''A||B''|Released', false);
        R += ' ~4' + Cell_CD('DE', 'Released|''A||B''', false);
        R += ' ~5' + Cell_CD('DE', '''A||B''|''A||B''', false);
        R += ' ~6' + Cell_CD('DE', '''A||B''&<>Released', false);
        R += ' ~7' + Cell_CD('DE', '<>''A||B''&<>Released', false);
        R += ' ~8' + Cell_CD('DE', '''A|B''', false);
        R += ' ~9' + Cell_CD('DE', '''X||Y''', false);
        R += ' ~10' + Cell_CD('DE', '<>''X||Y''', false);
        R += ' ~11' + Cell_CD('DE', 'A||B', false);
        R += ' ~12' + Cell_CD('DE', '''A||B''|', false);
        R += ' ~13' + Cell_CD('DE', '''''|''A||B''', false);
        R += ' ~14' + Cell_CD('DE', '<>1', false);
        Assert.AreEqual(
            '~0 gf=[] rows=1,4,7, ~1 gf=[<>1] rows=1,3,4,6,7, ~2 gf=[] rows=1,4,7, ~3 gf=[|Released] ro' +
            'ws=1,3,4,6,7, ~4 gf=[Released|] rows=1,3,4,6,7, ~5 gf=[|] rows=1,4,7, ~6 gf=[] rows=1,4,7,' +
            ' ~7 gf=[<>1&<>2] rows=1,4,7, ~8 gf=[] rows=1,2,3,4,5,6,7,8, ~9 gf=[] rows=1,4,7, ~10 err=T' +
            'he filter "<>''X||Y''" is not valid for the DE field on the ETB Line table. ''X||Y'' is not an' +
            ' option. ~11 gf=[] rows=1,4,7, ~12 gf=[|] rows=1,4,7, ~13 gf=[] rows=1,4,7, ~14 gf=[<>1] r' +
            'ows=1,3,4,6,7,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_TW()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_TW('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_TW('E', 'Open&=Open', true);
        R += ' ~2' + Cell_TW('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_TW('E', '=Closed|Open', true);
        R += ' ~4' + Cell_TW('E', '=Open&Open', true);
        R += ' ~5' + Cell_TW('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_TW('E', '=Open', true);
        R += ' ~7' + Cell_TW('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_TW('E', 'Open|=Open', true);
        R += ' ~9' + Cell_TW('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_TW('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_TW('E', 'Open|Closed', true);
        R += ' ~12' + Cell_TW('E', '<>Open', true);
        R += ' ~13' + Cell_TW('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~1 set{F g0 [];A' +
            ' g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~2 set{F g0 [<>Open|Closed];A g0 [<>Op' +
            'en|Closed];N g0 [<>Open|Closed];} gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{F g0 [Open];A g' +
            '0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~4 set{F g0 [];A g0 [];N g0 [];} gf=[]' +
            ' rows=1,2,3,4,5,6,7,8, walk{} ~5 set{F g0 [];A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8,' +
            ' walk{} ~6 set{F g0 [];A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~7 set{F g0 []' +
            ';A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{F g0 [Open];A g0 [Open];N g0 ' +
            '[Open];} gf=[Open] rows=1,4,7, walk{} ~9 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Ope' +
            'n] rows=1,4,7, walk{} ~10 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, ' +
            'walk{} ~11 set{F g0 [Open|Closed];A g0 [Open|Closed];N g0 [Open|Closed];} gf=[Open|Closed]' +
            ' rows=1,2,4,5,7,8, walk{} ~12 set{F g0 [<>Open];A g0 [<>Open];N g0 [<>Open];} gf=[<>0] row' +
            's=2,3,5,6,8, walk{} ~13 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, wa' +
            'lk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_LT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LT('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_LT('E', 'Open&=Open', true);
        R += ' ~2' + Cell_LT('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_LT('E', '=Closed|Open', true);
        R += ' ~4' + Cell_LT('E', '=Open&Open', true);
        R += ' ~5' + Cell_LT('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_LT('E', '=Open', true);
        R += ' ~7' + Cell_LT('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_LT('E', 'Open|=Open', true);
        R += ' ~9' + Cell_LT('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_LT('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_LT('E', 'Open|Closed', true);
        R += ' ~12' + Cell_LT('E', '<>Open', true);
        R += ' ~13' + Cell_LT('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~1 set{F g0 [];A' +
            ' g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~2 set{F g0 [<>Open|Closed];A g0 [<>Op' +
            'en|Closed];N g0 [<>Open|Closed];} gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{F g0 [Open];A g' +
            '0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~4 set{F g0 [];A g0 [];N g0 [];} gf=[]' +
            ' rows=1,2,3,4,5,6,7,8, walk{} ~5 set{F g0 [];A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8,' +
            ' walk{} ~6 set{F g0 [];A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~7 set{F g0 []' +
            ';A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{F g0 [Open];A g0 [Open];N g0 ' +
            '[Open];} gf=[Open] rows=1,4,7, walk{} ~9 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Ope' +
            'n] rows=1,4,7, walk{} ~10 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, ' +
            'walk{} ~11 set{F g0 [Open|Closed];A g0 [Open|Closed];N g0 [Open|Closed];} gf=[Open|Closed]' +
            ' rows=1,2,4,5,7,8, walk{} ~12 set{F g0 [<>Open];A g0 [<>Open];N g0 [<>Open];} gf=[<>0] row' +
            's=2,3,5,6,8, walk{} ~13 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, wa' +
            'lk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_PG()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PG('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_PG('E', 'Open&=Open', true);
        R += ' ~2' + Cell_PG('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_PG('E', '=Closed|Open', true);
        R += ' ~4' + Cell_PG('E', '=Open&Open', true);
        R += ' ~5' + Cell_PG('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_PG('E', '=Open', true);
        R += ' ~7' + Cell_PG('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_PG('E', 'Open|=Open', true);
        R += ' ~9' + Cell_PG('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_PG('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_PG('E', 'Open|Closed', true);
        R += ' ~12' + Cell_PG('E', '<>Open', true);
        R += ' ~13' + Cell_PG('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~1 set{F g0 [];A' +
            ' g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~2 set{F g0 [<>Open|Closed];A g0 [<>Op' +
            'en|Closed];N g0 [<>Open|Closed];} gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{F g0 [Open];A g' +
            '0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~4 set{F g0 [];A g0 [];N g0 [];} gf=[]' +
            ' rows=1,2,3,4,5,6,7,8, walk{} ~5 set{F g0 [];A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8,' +
            ' walk{} ~6 set{F g0 [];A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~7 set{F g0 []' +
            ';A g0 [];N g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{F g0 [Open];A g0 [Open];N g0 ' +
            '[Open];} gf=[Open] rows=1,4,7, walk{} ~9 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Ope' +
            'n] rows=1,4,7, walk{} ~10 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, ' +
            'walk{} ~11 set{F g0 [Open|Closed];A g0 [Open|Closed];N g0 [Open|Closed];} gf=[Open|Closed]' +
            ' rows=1,2,4,5,7,8, walk{} ~12 set{F g0 [<>Open];A g0 [<>Open];N g0 [<>Open];} gf=[<>0] row' +
            's=2,3,5,6,8, walk{} ~13 set{F g0 [Open];A g0 [Open];N g0 [Open];} gf=[Open] rows=1,4,7, wa' +
            'lk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_LF()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LF('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_LF('E', 'Open&=Open', true);
        R += ' ~2' + Cell_LF('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_LF('E', '=Closed|Open', true);
        R += ' ~4' + Cell_LF('E', '=Open&Open', true);
        R += ' ~5' + Cell_LF('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_LF('E', '=Open', true);
        R += ' ~7' + Cell_LF('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_LF('E', 'Open|=Open', true);
        R += ' ~9' + Cell_LF('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_LF('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_LF('E', 'Open|Closed', true);
        R += ' ~12' + Cell_LF('E', '<>Open', true);
        R += ' ~13' + Cell_LF('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{F g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~1 set{F g0 [];} gf=[] rows=1,2,3,4,5,6,' +
            '7,8, walk{} ~2 set{F g0 [<>Open|Closed];} gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{F g0 [O' +
            'pen];} gf=[Open] rows=1,4,7, walk{} ~4 set{F g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~5' +
            ' set{F g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~6 set{F g0 [];} gf=[] rows=1,2,3,4,5,6,' +
            '7,8, walk{} ~7 set{F g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{F g0 [Open];} gf=[O' +
            'pen] rows=1,4,7, walk{} ~9 set{F g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~10 set{F g0 [Op' +
            'en];} gf=[Open] rows=1,4,7, walk{} ~11 set{F g0 [Open|Closed];} gf=[Open|Closed] rows=1,2,' +
            '4,5,7,8, walk{} ~12 set{F g0 [<>Open];} gf=[<>0] rows=2,3,5,6,8, walk{} ~13 set{F g0 [Open' +
            '];} gf=[Open] rows=1,4,7, walk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_LA()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LA('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_LA('E', 'Open&=Open', true);
        R += ' ~2' + Cell_LA('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_LA('E', '=Closed|Open', true);
        R += ' ~4' + Cell_LA('E', '=Open&Open', true);
        R += ' ~5' + Cell_LA('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_LA('E', '=Open', true);
        R += ' ~7' + Cell_LA('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_LA('E', 'Open|=Open', true);
        R += ' ~9' + Cell_LA('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_LA('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_LA('E', 'Open|Closed', true);
        R += ' ~12' + Cell_LA('E', '<>Open', true);
        R += ' ~13' + Cell_LA('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{A g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~1 set{A g0 [];} gf=[] rows=1,2,3,4,5,6,' +
            '7,8, walk{} ~2 set{A g0 [<>Open|Closed];} gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{A g0 [O' +
            'pen];} gf=[Open] rows=1,4,7, walk{} ~4 set{A g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~5' +
            ' set{A g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~6 set{A g0 [];} gf=[] rows=1,2,3,4,5,6,' +
            '7,8, walk{} ~7 set{A g0 [];} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{A g0 [Open];} gf=[O' +
            'pen] rows=1,4,7, walk{} ~9 set{A g0 [Open];} gf=[Open] rows=1,4,7, walk{} ~10 set{A g0 [Op' +
            'en];} gf=[Open] rows=1,4,7, walk{} ~11 set{A g0 [Open|Closed];} gf=[Open|Closed] rows=1,2,' +
            '4,5,7,8, walk{} ~12 set{A g0 [<>Open];} gf=[<>0] rows=2,3,5,6,8, walk{} ~13 set{A g0 [Open' +
            '];} gf=[Open] rows=1,4,7, walk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_LD()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_LD('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_LD('E', 'Open&=Open', true);
        R += ' ~2' + Cell_LD('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_LD('E', '=Closed|Open', true);
        R += ' ~4' + Cell_LD('E', '=Open&Open', true);
        R += ' ~5' + Cell_LD('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_LD('E', '=Open', true);
        R += ' ~7' + Cell_LD('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_LD('E', 'Open|=Open', true);
        R += ' ~9' + Cell_LD('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_LD('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_LD('E', 'Open|Closed', true);
        R += ' ~12' + Cell_LD('E', '<>Open', true);
        R += ' ~13' + Cell_LD('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{} gf=[Open] rows=1,4,7, walk{} ~1 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~2 set{}' +
            ' gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{} gf=[Open] rows=1,4,7, walk{} ~4 set{} gf=[] ro' +
            'ws=1,2,3,4,5,6,7,8, walk{} ~5 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~6 set{} gf=[] rows' +
            '=1,2,3,4,5,6,7,8, walk{} ~7 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{} gf=[Open] ro' +
            'ws=1,4,7, walk{} ~9 set{} gf=[Open] rows=1,4,7, walk{} ~10 set{} gf=[Open] rows=1,4,7, wal' +
            'k{} ~11 set{} gf=[Open|Closed] rows=1,2,4,5,7,8, walk{} ~12 set{} gf=[<>0] rows=2,3,5,6,8,' +
            ' walk{} ~13 set{} gf=[Open] rows=1,4,7, walk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_WT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_WT('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_WT('E', 'Open&=Open', true);
        R += ' ~2' + Cell_WT('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_WT('E', '=Closed|Open', true);
        R += ' ~4' + Cell_WT('E', '=Open&Open', true);
        R += ' ~5' + Cell_WT('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_WT('E', '=Open', true);
        R += ' ~7' + Cell_WT('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_WT('E', 'Open|=Open', true);
        R += ' ~9' + Cell_WT('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_WT('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_WT('E', 'Open|Closed', true);
        R += ' ~12' + Cell_WT('E', '<>Open', true);
        R += ' ~13' + Cell_WT('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{} gf=[Open] rows=1,4,7, walk{} ~1 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~2 set{}' +
            ' gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{} gf=[Open] rows=1,4,7, walk{} ~4 set{} gf=[] ro' +
            'ws=1,2,3,4,5,6,7,8, walk{} ~5 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~6 set{} gf=[] rows' +
            '=1,2,3,4,5,6,7,8, walk{} ~7 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{} gf=[Open] ro' +
            'ws=1,4,7, walk{} ~9 set{} gf=[Open] rows=1,4,7, walk{} ~10 set{} gf=[Open] rows=1,4,7, wal' +
            'k{} ~11 set{} gf=[Open|Closed] rows=1,2,4,5,7,8, walk{} ~12 set{} gf=[<>0] rows=2,3,5,6,8,' +
            ' walk{} ~13 set{} gf=[Open] rows=1,4,7, walk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G4_PT()
    var
        R: Text;
    begin
        R += ' ~0' + Cell_PT('E', 'Open|=Closed', true);
        R += ' ~1' + Cell_PT('E', 'Open&=Open', true);
        R += ' ~2' + Cell_PT('E', '<>Open|=Closed', true);
        R += ' ~3' + Cell_PT('E', '=Closed|Open', true);
        R += ' ~4' + Cell_PT('E', '=Open&Open', true);
        R += ' ~5' + Cell_PT('E', '<>Open&=Closed', true);
        R += ' ~6' + Cell_PT('E', '=Open', true);
        R += ' ~7' + Cell_PT('E', '=Closed|=Open', true);
        R += ' ~8' + Cell_PT('E', 'Open|=Open', true);
        R += ' ~9' + Cell_PT('E', 'Open|=Nothing', true);
        R += ' ~10' + Cell_PT('E', '=Nothing|Open', true);
        R += ' ~11' + Cell_PT('E', 'Open|Closed', true);
        R += ' ~12' + Cell_PT('E', '<>Open', true);
        R += ' ~13' + Cell_PT('E', 'Open', true);
        Assert.AreEqual(
            '~0 set{} gf=[Open] rows=1,4,7, walk{} ~1 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~2 set{}' +
            ' gf=[<>0|1] rows=2,3,5,6,8, walk{} ~3 set{} gf=[Open] rows=1,4,7, walk{} ~4 set{} gf=[] ro' +
            'ws=1,2,3,4,5,6,7,8, walk{} ~5 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~6 set{} gf=[] rows' +
            '=1,2,3,4,5,6,7,8, walk{} ~7 set{} gf=[] rows=1,2,3,4,5,6,7,8, walk{} ~8 set{} gf=[Open] ro' +
            'ws=1,4,7, walk{} ~9 set{} gf=[Open] rows=1,4,7, walk{} ~10 set{} gf=[Open] rows=1,4,7, wal' +
            'k{} ~11 set{} gf=[Open|Closed] rows=1,2,4,5,7,8, walk{} ~12 set{} gf=[<>0] rows=2,3,5,6,8,' +
            ' walk{} ~13 set{} gf=[Open] rows=1,4,7, walk{}',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EB_walk_1()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', '=Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', '<>''''', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', 'Released', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', 'Released|Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', 'Nothing', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', 'Pending Approval', true);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EB <>Open -> gf=[<>1] row' +
            's=1,3,4,5,7,8, |EB Open -> gf=[1] rows=2,6, ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows' +
            '=1,2,3,4,5,6,7,8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB =Open -> gf=[<>1] rows=1,3,' +
            '4,5,7,8, ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EB <>Open -> gf=' +
            '[<>1] rows=1,3,4,5,7,8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |E' +
            'B =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB <>'''' -' +
            '> gf=[<>0] rows=2,3,4,6,7,8, ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,' +
            '8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB Released -> gf=[2] rows=3,7, ## |IsHist =0' +
            ' -> gf=[] |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8' +
            ', |EB Released|Open -> gf=[Released|Open] rows=2,3,6,7, ## |IsHist =0 -> gf=[] |EB =Open -' +
            '> gf=[] rows=1,2,3,4,5,6,7,8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB Nothing -> gf=[' +
            '<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EB' +
            ' <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB Pending Approval -> gf=[3] rows=4,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EB_walk_2()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', '=Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EB', '<>''''', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', 'Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', 'Open', true);
        R += Step_WT(P, 'EB', '=Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', 'Open', true);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB Open -> gf=[1] rows=2,' +
            '6, ## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB =Open -> gf=[<>1] r' +
            'ows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB <>Ope' +
            'n -> gf=[<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>1] rows=1,3,4,5' +
            ',7,8, |EB <>'''' -> gf=[<>0] rows=2,3,4,6,7,8, ## |IsHist =0 -> gf=[] |EB Open -> gf=[Open] ' +
            'rows=2,6, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EB Open -> gf=[' +
            'Open] rows=2,6, |EB =Open -> gf=[Open] rows=2,6, ## |IsHist =0 -> gf=[] |EB =Open -> gf=[]' +
            ' rows=1,2,3,4,5,6,7,8, |EB Open -> gf=[Open] rows=2,6,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EB_nowalk_1()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '<>''''', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Released', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Released|Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Nothing', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Pending Approval', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB Open -> gf=[1] ## |Is' +
            'Hist =0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB =Open -> gf=[<>1] ## |IsHis' +
            't =0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB <>Open -> gf=[<>1] ## |IsHist ' +
            '=0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB <>'''' -> gf=[<>0] ## |IsHist =0 -' +
            '> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB Released -> gf=[2] ## |IsHist =0 -> ' +
            'gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB Released|Open -> gf=[Released|Open] ##' +
            ' |IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB Nothing -> gf=[<>1] ## ' +
            '|IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EB Pending Approval -> gf=[' +
            '3] ## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>1] |EB Open -> gf=[1] ## |IsHist =0 -> gf=[]' +
            ' |EB <>Open -> gf=[<>1] |EB =Open -> gf=[<>1] ## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>1' +
            '] |EB <>Open -> gf=[<>1]',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EB_nowalk_2()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '<>''''', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', 'Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', 'Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>''''', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>''''', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>''''', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>''''', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>1] |EB <>'''' -> gf=[<>0] ## |IsHist =0 -> gf=[] ' +
            '|EB Open -> gf=[Open] |EB <>Open -> gf=[<>1] ## |IsHist =0 -> gf=[] |EB Open -> gf=[Open] ' +
            '|EB =Open -> gf=[Open] ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB Open -> gf=[Open] ## ' +
            '|IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB =Open -> gf=[] ## |IsHist =0 -> gf=[] |EB =Open' +
            ' -> gf=[] |EB <>'''' -> gf=[<>0] ## |IsHist =0 -> gf=[] |EB <>'''' -> gf=[<>0] |EB Open -> gf=' +
            '[1] ## |IsHist =0 -> gf=[] |EB <>'''' -> gf=[<>0] |EB =Open -> gf=[<>0] ## |IsHist =0 -> gf=' +
            '[] |EB <>'''' -> gf=[<>0] |EB <>Open -> gf=[<>1] ## |IsHist =0 -> gf=[] |EB <>Open -> gf=[<>' +
            '1] |EB =Open -> gf=[<>1] |EB Open -> gf=[1] ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB ' +
            '<>Open -> gf=[<>1] |EB Open -> gf=[1] |EB <>Open -> gf=[<>1] |EB =Open -> gf=[<>1]',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EC_walk_1()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', '=Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', '<>''''', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Released', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Released|Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Nothing', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Pending Approval', true);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EC =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EC <>Open -> gf=[<>1] row' +
            's=1,3,4,5,7,8, |EC Open -> gf=[1] rows=2,6, ## |IsHist =0 -> gf=[] |EC =Open -> gf=[] rows' +
            '=1,2,3,4,5,6,7,8, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC =Open -> gf=[<>1] rows=1,3,' +
            '4,5,7,8, ## |IsHist =0 -> gf=[] |EC =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EC <>Open -> gf=' +
            '[<>1] rows=1,3,4,5,7,8, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |E' +
            'C =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC <>'''' -' +
            '> gf=[<>0] rows=2,3,4,6,7,8, ## |IsHist =0 -> gf=[] |EC =Open -> gf=[] rows=1,2,3,4,5,6,7,' +
            '8, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC Released -> gf=[2] rows=3,7, ## |IsHist =0' +
            ' -> gf=[] |EC =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8' +
            ', |EC Released|Open -> gf=[Released|Open] rows=2,3,6,7, ## |IsHist =0 -> gf=[] |EC =Open -' +
            '> gf=[] rows=1,2,3,4,5,6,7,8, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC Nothing -> gf=[' +
            '<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EC =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EC' +
            ' <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC Pending Approval -> gf=[3] rows=4,8,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EC_walk_2()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', '=Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', '<>''''', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', 'Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', 'Open', true);
        R += Step_WT(P, 'EC', '=Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', 'Open', true);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC Open -> gf=[1] rows=2,' +
            '6, ## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC =Open -> gf=[<>1] r' +
            'ows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC <>Ope' +
            'n -> gf=[<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>1] rows=1,3,4,5' +
            ',7,8, |EC <>'''' -> gf=[<>0] rows=2,3,4,6,7,8, ## |IsHist =0 -> gf=[] |EC Open -> gf=[Open] ' +
            'rows=2,6, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, ## |IsHist =0 -> gf=[] |EC Open -> gf=[' +
            'Open] rows=2,6, |EC =Open -> gf=[Open] rows=2,6, ## |IsHist =0 -> gf=[] |EC =Open -> gf=[]' +
            ' rows=1,2,3,4,5,6,7,8, |EC Open -> gf=[Open] rows=2,6,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EC_nowalk_1()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '<>''''', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Released', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Released|Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Nothing', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Pending Approval', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC Open -> gf=[1] ## |Is' +
            'Hist =0 -> gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC =Open -> gf=[<>1] ## |IsHis' +
            't =0 -> gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC <>Open -> gf=[<>1] ## |IsHist ' +
            '=0 -> gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC <>'''' -> gf=[<>0] ## |IsHist =0 -' +
            '> gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC Released -> gf=[2] ## |IsHist =0 -> ' +
            'gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC Released|Open -> gf=[Released|Open] ##' +
            ' |IsHist =0 -> gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC Nothing -> gf=[<>1] ## ' +
            '|IsHist =0 -> gf=[] |EC =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC Pending Approval -> gf=[' +
            '3] ## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>1] |EC Open -> gf=[1] ## |IsHist =0 -> gf=[]' +
            ' |EC <>Open -> gf=[<>1] |EC =Open -> gf=[<>1] ## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>1' +
            '] |EC <>Open -> gf=[<>1]',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_EC_nowalk_2()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '<>''''', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', 'Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', 'Open', false);
        R += Step_WT(P, 'EC', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>''''', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>''''', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>''''', false);
        R += Step_WT(P, 'EC', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>''''', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', '=Open', false);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>1] |EC <>'''' -> gf=[<>0] ## |IsHist =0 -> gf=[] ' +
            '|EC Open -> gf=[Open] |EC <>Open -> gf=[<>1] ## |IsHist =0 -> gf=[] |EC Open -> gf=[Open] ' +
            '|EC =Open -> gf=[Open] ## |IsHist =0 -> gf=[] |EC =Open -> gf=[] |EC Open -> gf=[Open] ## ' +
            '|IsHist =0 -> gf=[] |EC =Open -> gf=[] |EC =Open -> gf=[] ## |IsHist =0 -> gf=[] |EC =Open' +
            ' -> gf=[] |EC <>'''' -> gf=[<>0] ## |IsHist =0 -> gf=[] |EC <>'''' -> gf=[<>0] |EC Open -> gf=' +
            '[1] ## |IsHist =0 -> gf=[] |EC <>'''' -> gf=[<>0] |EC =Open -> gf=[<>0] ## |IsHist =0 -> gf=' +
            '[] |EC <>'''' -> gf=[<>0] |EC <>Open -> gf=[<>1] ## |IsHist =0 -> gf=[] |EC <>Open -> gf=[<>' +
            '1] |EC =Open -> gf=[<>1] |EC Open -> gf=[1] ## |IsHist =0 -> gf=[] |EC =Open -> gf=[] |EC ' +
            '<>Open -> gf=[<>1] |EC Open -> gf=[1] |EC <>Open -> gf=[<>1] |EC =Open -> gf=[<>1]',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_cross_walk()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EC', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EB', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'EC', '=Open', true);
        R += Step_WT(P, 'EC', '<>Open', true);
        R += Step_WT(P, 'EC', 'Open', true);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', true);
        R += Step_WT(P, 'EB', '<>Open', true);
        R += Step_WT(P, 'OA', 'Released', true);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EB <>Open -> gf=[<>1] row' +
            's=1,3,4,5,7,8, |EC Open -> gf=[Open] rows= ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=' +
            '1,2,3,4,5,6,7,8, |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EB Open -> gf=[Open] rows= ## |' +
            'IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EC <>Open -> gf=[<>1] rows=1,' +
            '3,4,5,7,8, |EC Open -> gf=[1] rows=2,6, ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] rows=1,2' +
            ',3,4,5,6,7,8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC =Open -> gf=[] rows=1,3,4,5,7,8' +
            ', |EC <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |EC Open -> gf=[1] rows= ## |IsHist =0 -> gf=[]' +
            ' |EB =Open -> gf=[] rows=1,2,3,4,5,6,7,8, |EB <>Open -> gf=[<>1] rows=1,3,4,5,7,8, |OA Rel' +
            'eased -> gf=[Released] rows=3,',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G3_cross_nowalk()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EC', '=Open', false);
        R += Step_WT(P, 'EC', '<>Open', false);
        R += Step_WT(P, 'EC', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##' + Step_WT(P, 'IsHist', '=0', false);
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'OA', 'Released', false);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EC Open -> gf=[Open] ## ' +
            '|IsHist =0 -> gf=[] |EB =Open -> gf=[] |EC <>Open -> gf=[<>1] |EB Open -> gf=[Open] ## |Is' +
            'Hist =0 -> gf=[] |EB =Open -> gf=[] |EC <>Open -> gf=[<>1] |EC Open -> gf=[1] ## |IsHist =' +
            '0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |EC =Open -> gf=[] |EC <>Open -> gf=[' +
            '<>1] |EC Open -> gf=[1] ## |IsHist =0 -> gf=[] |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] |' +
            'OA Released -> gf=[Released]',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G5_WT()
    var
        P: TestPage "ETB WT";
        R: Text;
    begin
        Open_WT(P);
        if P.First() then;
        R += ' ##';
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##';
        R += Step_WT(P, 'EB', '=Open', false);
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##';
        R += Step_WT(P, 'EB', '<>''''', false);
        R += Step_WT(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##';
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##';
        R += Step_WT(P, 'EB', 'Open', false);
        R += Step_WT(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##';
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Released', false);
        P.Close();
        Clear(P);
        Open_WT(P);
        if P.First() then;
        R += ' ##';
        R += Step_WT(P, 'EB', '<>Open', false);
        R += Step_WT(P, 'EB', 'Released|Open', false);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |EB <>Open -> gf=[<>1] |EB Open -> gf=[1] ## |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] ' +
            '|EB Open -> gf=[1] ## |EB <>'''' -> gf=[<>0] |EB Open -> gf=[1] ## |EB <>Open -> gf=[<>1] |E' +
            'B =Open -> gf=[<>1] ## |EB Open -> gf=[Open] |EB =Open -> gf=[Open] ## |EB <>Open -> gf=[<' +
            '>1] |EB Released -> gf=[2] ## |EB <>Open -> gf=[<>1] |EB Released|Open -> gf=[Released|Ope' +
            'n]',
            R.Trim(), 'BC reading');
    end;

    [Test]
    procedure G5_LD()
    var
        P: TestPage "ETB LD";
        R: Text;
    begin
        Open_LD(P);
        if P.First() then;
        R += ' ##';
        R += Step_LD(P, 'EB', '<>Open', false);
        R += Step_LD(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_LD(P);
        if P.First() then;
        R += ' ##';
        R += Step_LD(P, 'EB', '=Open', false);
        R += Step_LD(P, 'EB', '<>Open', false);
        R += Step_LD(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_LD(P);
        if P.First() then;
        R += ' ##';
        R += Step_LD(P, 'EB', '<>''''', false);
        R += Step_LD(P, 'EB', 'Open', false);
        P.Close();
        Clear(P);
        Open_LD(P);
        if P.First() then;
        R += ' ##';
        R += Step_LD(P, 'EB', '<>Open', false);
        R += Step_LD(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_LD(P);
        if P.First() then;
        R += ' ##';
        R += Step_LD(P, 'EB', 'Open', false);
        R += Step_LD(P, 'EB', '=Open', false);
        P.Close();
        Clear(P);
        Open_LD(P);
        if P.First() then;
        R += ' ##';
        R += Step_LD(P, 'EB', '<>Open', false);
        R += Step_LD(P, 'EB', 'Released', false);
        P.Close();
        Clear(P);
        Open_LD(P);
        if P.First() then;
        R += ' ##';
        R += Step_LD(P, 'EB', '<>Open', false);
        R += Step_LD(P, 'EB', 'Released|Open', false);
        P.Close();
        Clear(P);
        Assert.AreEqual(
            '## |EB <>Open -> gf=[<>1] |EB Open -> gf=[1] ## |EB =Open -> gf=[] |EB <>Open -> gf=[<>1] ' +
            '|EB Open -> gf=[1] ## |EB <>'''' -> gf=[<>0] |EB Open -> gf=[1] ## |EB <>Open -> gf=[<>1] |E' +
            'B =Open -> gf=[<>1] ## |EB Open -> gf=[Open] |EB =Open -> gf=[Open] ## |EB <>Open -> gf=[<' +
            '>1] |EB Released -> gf=[2] ## |EB <>Open -> gf=[<>1] |EB Released|Open -> gf=[Released|Ope' +
            'n]',
            R.Trim(), 'BC reading');
    end;
}
