// Objects of ExtendedWorksheetBlankCellTests.al.
// Part pages: "XA HXB <table> <source>". K = every filtered field is in the primary key, N = only "Entry No." is, A = N with
// PopulateAllFields, T K = K as a temporary part table. Hosts: "XA HXB H <place> <table> <source>". The source names where the
// filters of the part come from: S00 none (or AL code), VC/VR SourceTableView const / ranges, LF/LC/LR SubPageLink field / const /
// ranges, PC SubPageView, VPS/VPO view and SubPageView equal / different, CPO link const and different SubPageView, FP link fields
// and SubPageView, VCO view and different link const, VLF view and link fields, VPX view and SubPageView on different fields.

namespace AlLanguage.TestPage;

codeunit 93983 "XA HXB Log"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Moments: Text;
        OpCode: Text;
        FilterNo: Integer;

    procedure Initialize(NewOp: Text; NewGroup: Integer; Data: Text)
    var
        Prov: Record "XA HXB Prov";
    begin
        ClearRows();
        Prov.DeleteAll();
        Prov.AddRows();
        case Data of
            'same':
                begin
                    Store(1, 7, 'K', 2, true);
                    Store(3, 7, 'K', 2, true);
                end;
            'code':
                begin
                    Store(1, 5, 'V', 1, true);
                    Store(3, 5, 'V', 1, true);
                end;
            'row':
                begin
                    Store(1, 1, 'H1', 1, true);
                    Store(3, 3, 'H3', 1, true);
                end;
            'rng':
                begin
                    Store(1, 5, 'K', 1, true);
                    Store(3, 5, 'K', 1, true);
                end;
        end;
        Buffer := '';
        Moments := '';
        OpCode := NewOp;
        FilterNo := NewGroup;
    end;

    local procedure Store(No: Integer; I: Integer; C: Code[10]; O: Integer; B: Boolean)
    var
        K: Record "XA HXB K";
        N: Record "XA HXB N";
    begin
        K."Entry No." := No;
        K."Group No." := No;
        K.FInt := I;
        K.FCode := C;
        K.FOpt := O;
        K.FBool := B;
        K.Other := 'row';
        K.Insert();
        N.TransferFields(K);
        N.Insert();
    end;

    procedure ClearRows()
    var
        K: Record "XA HXB K";
        N: Record "XA HXB N";
    begin
        K.DeleteAll();
        N.DeleteAll();
    end;

    procedure Add(Entry: Text)
    begin
        Buffer += Entry;
    end;

    procedure Mark(Moment: Text)
    begin
        Moments += Moment + '[' + Buffer + ']';
        Buffer := '';
    end;

    procedure Taken(): Text
    begin
        exit(Moments);
    end;

    procedure Op(): Text
    begin
        exit(OpCode);
    end;

    procedure Group(): Integer
    begin
        exit(FilterNo);
    end;
}

table 93980 "XA HXB Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; HCode; Code[10]) { }
        field(3; HOpt; Option) { OptionMembers = Z,A,B; }
        field(4; HBool; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    procedure AddRows()
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Id := I;
            HCode := 'H' + Format(I);
            if I = 2 then
                HOpt := HOpt::B
            else
                HOpt := HOpt::A;
            HBool := true;
            Insert();
        end;
        FindFirst();
    end;
}

table 93981 "XA HXB Prov"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; HCode; Code[10]) { }
        field(3; HOpt; Option) { OptionMembers = Z,A,B; }
        field(4; HBool; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    procedure AddRows()
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Id := I;
            HCode := 'H' + Format(I);
            if I = 2 then
                HOpt := HOpt::B
            else
                HOpt := HOpt::A;
            HBool := true;
            Insert();
        end;
    end;
}

table 93982 "XA HXB K"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Group No."; Integer) { }
        field(3; FInt; Integer) { }
        field(4; FCode; Code[10]) { }
        field(5; FOpt; Option) { OptionMembers = Z,A,B; }
        field(6; FBool; Boolean) { }
        field(7; Other; Text[10]) { InitValue = 'init'; }
    }

    keys { key(PK; "Entry No.", FInt, FCode, FOpt, FBool) { Clustered = true; } }

    procedure Describe(): Text
    var
        BoolText: Text;
    begin
        if FBool then
            BoolText := 'T'
        else
            BoolText := 'F';
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6,%7;', "Entry No.", "Group No.", FInt, FCode, FOpt, BoolText, CopyStr(Other, 1, 1)));
    end;
}

table 93983 "XA HXB N"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Group No."; Integer) { }
        field(3; FInt; Integer) { }
        field(4; FCode; Code[10]) { }
        field(5; FOpt; Option) { OptionMembers = Z,A,B; }
        field(6; FBool; Boolean) { }
        field(7; Other; Text[10]) { InitValue = 'init'; }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }

    procedure Describe(): Text
    var
        BoolText: Text;
    begin
        if FBool then
            BoolText := 'T'
        else
            BoolText := 'F';
        exit(StrSubstNo('%1,%2,%3,%4,%5,%6,%7;', "Entry No.", "Group No.", FInt, FCode, FOpt, BoolText, CopyStr(Other, 1, 1)));
    end;
}

page 97200 "XA HXB K S00"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() <> '' then begin
            Rec.FilterGroup(Log.Group());
            case Log.Op() of
                'SR':
                    begin
                        Rec.SetRange(FInt, 5);
                        Rec.SetRange(FCode, 'V');
                        Rec.SetRange(FOpt, Rec.FOpt::A);
                        Rec.SetRange(FBool, true);
                    end;
                'SF1':
                    begin
                        Rec.SetFilter(FInt, '5');
                        Rec.SetFilter(FCode, 'V');
                        Rec.SetFilter(FOpt, 'A');
                        Rec.SetFilter(FBool, 'true');
                    end;
                'EQ':
                    begin
                        Rec.SetFilter(FInt, '=5');
                        Rec.SetFilter(FCode, '=V');
                        Rec.SetFilter(FOpt, '=A');
                        Rec.SetFilter(FBool, '=true');
                    end;
                'RNG':
                    begin
                        Rec.SetRange(FInt, 1, 9);
                        Rec.SetRange(FCode, 'K', 'L');
                        Rec.SetRange(FOpt, Rec.FOpt::A, Rec.FOpt::B);
                        Rec.SetRange(FBool, false, true);
                    end;
            end;
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97201 "XA HXB K VC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() = 'OTHER' then begin
            Rec.FilterGroup(Log.Group());
            Rec.SetRange(FInt, 5);
            Rec.SetRange(FCode, 'V');
            Rec.SetRange(FOpt, Rec.FOpt::A);
            Rec.SetRange(FBool, false);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97202 "XA HXB K VR"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableView = where(FInt = filter(1 .. 9), FCode = filter('K' | 'L'), FOpt = filter(A | B), FBool = filter(true | false));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97203 "XA HXB K LF"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() = 'OTHER' then begin
            Rec.FilterGroup(Log.Group());
            Rec.SetRange(FInt, 5);
            Rec.SetRange(FCode, 'V');
            Rec.SetRange(FOpt, Rec.FOpt::A);
            Rec.SetRange(FBool, false);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97204 "XA HXB K LC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() = 'OTHER' then begin
            Rec.FilterGroup(Log.Group());
            Rec.SetRange(FInt, 5);
            Rec.SetRange(FCode, 'V');
            Rec.SetRange(FOpt, Rec.FOpt::A);
            Rec.SetRange(FBool, false);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97205 "XA HXB K LR"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97206 "XA HXB K PC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97207 "XA HXB K VPS"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97208 "XA HXB K VPO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97209 "XA HXB K CPO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97210 "XA HXB K FP"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97211 "XA HXB K VCO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97212 "XA HXB K VLF"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableView = where(FInt = const(2), FCode = const('H2'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97213 "XA HXB K VPX"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableView = where(FInt = const(7), FCode = const('K'));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97214 "XA HXB N S00"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97215 "XA HXB N VC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97216 "XA HXB N VR"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    SourceTableView = where(FInt = filter(1 .. 9), FCode = filter('K' | 'L'), FOpt = filter(A | B), FBool = filter(true | false));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97217 "XA HXB N LF"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97218 "XA HXB N LC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97219 "XA HXB N LR"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97220 "XA HXB N PC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97221 "XA HXB N VPS"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97222 "XA HXB N VPO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97223 "XA HXB N CPO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97224 "XA HXB N FP"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97225 "XA HXB N VCO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97226 "XA HXB N VLF"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    SourceTableView = where(FInt = const(2), FCode = const('H2'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97227 "XA HXB N VPX"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    SourceTableView = where(FInt = const(7), FCode = const('K'));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97228 "XA HXB A S00"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() = 'SR' then begin
            Rec.FilterGroup(Log.Group());
            Rec.SetRange(FInt, 5);
            Rec.SetRange(FCode, 'V');
            Rec.SetRange(FOpt, Rec.FOpt::A);
            Rec.SetRange(FBool, true);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97229 "XA HXB A VC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() = 'OTHER' then begin
            Rec.FilterGroup(Log.Group());
            Rec.SetRange(FInt, 5);
            Rec.SetRange(FCode, 'V');
            Rec.SetRange(FOpt, Rec.FOpt::A);
            Rec.SetRange(FBool, false);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97230 "XA HXB A VR"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;
    SourceTableView = where(FInt = filter(1 .. 9), FCode = filter('K' | 'L'), FOpt = filter(A | B), FBool = filter(true | false));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97231 "XA HXB A LF"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() = 'OTHER' then begin
            Rec.FilterGroup(Log.Group());
            Rec.SetRange(FInt, 5);
            Rec.SetRange(FCode, 'V');
            Rec.SetRange(FOpt, Rec.FOpt::A);
            Rec.SetRange(FBool, false);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97232 "XA HXB A LC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        if Log.Op() = 'OTHER' then begin
            Rec.FilterGroup(Log.Group());
            Rec.SetRange(FInt, 5);
            Rec.SetRange(FCode, 'V');
            Rec.SetRange(FOpt, Rec.FOpt::A);
            Rec.SetRange(FBool, false);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97233 "XA HXB A LR"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97234 "XA HXB A PC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97235 "XA HXB A VPS"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97236 "XA HXB A VPO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97237 "XA HXB A CPO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97238 "XA HXB A FP"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97239 "XA HXB A VCO"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97240 "XA HXB A VLF"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;
    SourceTableView = where(FInt = const(2), FCode = const('H2'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97241 "XA HXB A VPX"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;
    SourceTableView = where(FInt = const(7), FCode = const('K'));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97242 "XA HXB Prov Part"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB Prov";

    layout { area(Content) { field(IdF; Rec.Id) { } } }
}

page 97243 "XA HXB T K S00"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableTemporary = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        AddRow(1, 5, 'V', 1, true);
        AddRow(3, 5, 'V', 1, true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;

    local procedure AddRow(No: Integer; I: Integer; C: Code[10]; O: Integer; B: Boolean)
    begin
        Rec.Init();
        Rec."Entry No." := No;
        Rec."Group No." := No;
        Rec.FInt := I;
        Rec.FCode := C;
        Rec.FOpt := O;
        Rec.FBool := B;
        Rec.Other := 'row';
        Rec.Insert();
    end;
}

page 97244 "XA HXB T K VC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableTemporary = true;
    SourceTableView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true));

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        AddRow(1, 7, 'K', 2, true);
        AddRow(3, 7, 'K', 2, true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;

    local procedure AddRow(No: Integer; I: Integer; C: Code[10]; O: Integer; B: Boolean)
    begin
        Rec.Init();
        Rec."Entry No." := No;
        Rec."Group No." := No;
        Rec.FInt := I;
        Rec.FCode := C;
        Rec.FOpt := O;
        Rec.FBool := B;
        Rec.Other := 'row';
        Rec.Insert();
    end;
}

page 97245 "XA HXB T K LF"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableTemporary = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        AddRow(1, 1, 'H1', 1, true);
        AddRow(3, 3, 'H3', 1, true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;

    local procedure AddRow(No: Integer; I: Integer; C: Code[10]; O: Integer; B: Boolean)
    begin
        Rec.Init();
        Rec."Entry No." := No;
        Rec."Group No." := No;
        Rec.FInt := I;
        Rec.FCode := C;
        Rec.FOpt := O;
        Rec.FBool := B;
        Rec.Other := 'row';
        Rec.Insert();
    end;
}

page 97246 "XA HXB T K LC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableTemporary = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        AddRow(1, 7, 'K', 2, true);
        AddRow(3, 7, 'K', 2, true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;

    local procedure AddRow(No: Integer; I: Integer; C: Code[10]; O: Integer; B: Boolean)
    begin
        Rec.Init();
        Rec."Entry No." := No;
        Rec."Group No." := No;
        Rec.FInt := I;
        Rec.FCode := C;
        Rec.FOpt := O;
        Rec.FBool := B;
        Rec.Other := 'row';
        Rec.Insert();
    end;
}

page 97247 "XA HXB T K PC"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB K";
    SourceTableTemporary = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log";

    trigger OnOpenPage()
    begin
        AddRow(1, 7, 'K', 2, true);
        AddRow(3, 7, 'K', 2, true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;

    local procedure AddRow(No: Integer; I: Integer; C: Code[10]; O: Integer; B: Boolean)
    begin
        Rec.Init();
        Rec."Entry No." := No;
        Rec."Group No." := No;
        Rec.FInt := I;
        Rec.FCode := C;
        Rec.FOpt := O;
        Rec.FBool := B;
        Rec.Other := 'row';
        Rec.Insert();
    end;
}

page 97248 "XA HXB H FB K S00"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K S00") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97249 "XA HXB H FB K VC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K VC") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97250 "XA HXB H FB K VR"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K VR") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97251 "XA HXB H FB K LF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K LF") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97252 "XA HXB H FB K LC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K LC") { SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97253 "XA HXB H FB K LR"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K LR") { SubPageLink = "Group No." = field(Id), FInt = filter(1 .. 9), FCode = filter('K' | 'L'), FOpt = filter(A | B), FBool = filter(true | false); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97254 "XA HXB H FB K PC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K PC") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97255 "XA HXB H FB K VPS"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K VPS") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97256 "XA HXB H FB K VPO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K VPO") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97257 "XA HXB H FB K CPO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K CPO") { SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); SubPageView = where(FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97258 "XA HXB H FB K FP"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K FP") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); SubPageView = where(FInt = const(2), FCode = const('H2'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97259 "XA HXB H FB K VCO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K VCO") { SubPageLink = "Group No." = field(Id), FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97260 "XA HXB H FB K VLF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K VLF") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97261 "XA HXB H FB K VPX"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB K VPX") { SubPageLink = "Group No." = field(Id); SubPageView = where(FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97262 "XA HXB H FB N S00"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N S00") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97263 "XA HXB H FB N VC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N VC") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97264 "XA HXB H FB N VR"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N VR") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97265 "XA HXB H FB N LF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N LF") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97266 "XA HXB H FB N LC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N LC") { SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97267 "XA HXB H FB N LR"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N LR") { SubPageLink = "Group No." = field(Id), FInt = filter(1 .. 9), FCode = filter('K' | 'L'), FOpt = filter(A | B), FBool = filter(true | false); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97268 "XA HXB H FB N PC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N PC") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97269 "XA HXB H FB N VPS"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N VPS") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97270 "XA HXB H FB N VPO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N VPO") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97271 "XA HXB H FB N CPO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N CPO") { SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); SubPageView = where(FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97272 "XA HXB H FB N FP"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N FP") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); SubPageView = where(FInt = const(2), FCode = const('H2'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97273 "XA HXB H FB N VCO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N VCO") { SubPageLink = "Group No." = field(Id), FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97274 "XA HXB H FB N VLF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N VLF") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97275 "XA HXB H FB N VPX"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB N VPX") { SubPageLink = "Group No." = field(Id); SubPageView = where(FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97276 "XA HXB H FB A S00"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A S00") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97277 "XA HXB H FB A VC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A VC") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97278 "XA HXB H FB A VR"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A VR") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97279 "XA HXB H FB A LF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A LF") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97280 "XA HXB H FB A LC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A LC") { SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97281 "XA HXB H FB A LR"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A LR") { SubPageLink = "Group No." = field(Id), FInt = filter(1 .. 9), FCode = filter('K' | 'L'), FOpt = filter(A | B), FBool = filter(true | false); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97282 "XA HXB H FB A PC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A PC") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97283 "XA HXB H FB A VPS"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A VPS") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97284 "XA HXB H FB A VPO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A VPO") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97285 "XA HXB H FB A CPO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A CPO") { SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); SubPageView = where(FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97286 "XA HXB H FB A FP"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A FP") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); SubPageView = where(FInt = const(2), FCode = const('H2'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97287 "XA HXB H FB A VCO"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A VCO") { SubPageLink = "Group No." = field(Id), FInt = const(5), FCode = const('V'), FOpt = const(A), FBool = const(false); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97288 "XA HXB H FB A VLF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A VLF") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97289 "XA HXB H FB A VPX"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A VPX") { SubPageLink = "Group No." = field(Id); SubPageView = where(FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97290 "XA HXB H PROV K S00"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes)
        {
            part(Prov; "XA HXB Prov Part") { SubPageLink = Id = field(Id); }
            part(Info; "XA HXB K S00") { Provider = Prov; SubPageLink = "Group No." = field(Id); }
        }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97291 "XA HXB H PROV K VC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes)
        {
            part(Prov; "XA HXB Prov Part") { SubPageLink = Id = field(Id); }
            part(Info; "XA HXB K VC") { Provider = Prov; SubPageLink = "Group No." = field(Id); }
        }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97292 "XA HXB H PROV K LF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes)
        {
            part(Prov; "XA HXB Prov Part") { SubPageLink = Id = field(Id); }
            part(Info; "XA HXB K LF") { Provider = Prov; SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); }
        }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97293 "XA HXB H PROV K LC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes)
        {
            part(Prov; "XA HXB Prov Part") { SubPageLink = Id = field(Id); }
            part(Info; "XA HXB K LC") { Provider = Prov; SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); }
        }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97294 "XA HXB H PROV K PC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes)
        {
            part(Prov; "XA HXB Prov Part") { SubPageLink = Id = field(Id); }
            part(Info; "XA HXB K PC") { Provider = Prov; SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); }
        }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97295 "XA HXB H TEMP K S00"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB T K S00") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97296 "XA HXB H TEMP K VC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB T K VC") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97297 "XA HXB H TEMP K LF"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB T K LF") { SubPageLink = "Group No." = field(Id), FInt = field(Id), FCode = field(HCode), FOpt = field(HOpt), FBool = field(HBool); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97298 "XA HXB H TEMP K LC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB T K LC") { SubPageLink = "Group No." = field(Id), FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97299 "XA HXB H TEMP K PC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB T K PC") { SubPageLink = "Group No." = field(Id); SubPageView = where(FInt = const(7), FCode = const('K'), FOpt = const(B), FBool = const(true)); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

page 97300 "XA HXB H CONT K VC"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R) { field(IdF; Rec.Id) { } }
            part(Info; "XA HXB K VC") { SubPageLink = "Group No." = field(Id); }
        }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}

// Log of "XA HXB Group One Tests". Its setup touches table "XA HXB N" only.
codeunit 93997 "XA HXB Log A"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Moments: Text;
        FilterNo: Integer;

    procedure Initialize(NewGroup: Integer)
    var
        N: Record "XA HXB N";
    begin
        N.DeleteAll();
        Store(1);
        Store(3);
        Buffer := '';
        Moments := '';
        FilterNo := NewGroup;
    end;

    local procedure Store(No: Integer)
    var
        N: Record "XA HXB N";
    begin
        N."Entry No." := No;
        N."Group No." := No;
        N.FInt := 5;
        N.FCode := 'V';
        N.FOpt := N.FOpt::A;
        N.FBool := true;
        N.Other := 'row';
        N.Insert();
    end;

    procedure Add(Entry: Text)
    begin
        Buffer += Entry;
    end;

    procedure Mark(Moment: Text)
    begin
        Moments += Moment + '[' + Buffer + ']';
        Buffer := '';
    end;

    procedure Taken(): Text
    begin
        exit(Moments);
    end;

    procedure Group(): Integer
    begin
        exit(FilterNo);
    end;
}

page 97301 "XA HXB A S00 SR1"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "XA HXB N";
    PopulateAllFields = true;

    layout { area(Content) { field(EntryF; Rec."Entry No.") { } } }

    var
        Log: Codeunit "XA HXB Log A";

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(Log.Group());
        Rec.SetRange(FInt, 5);
        Rec.SetRange(FCode, 'V');
        Rec.SetRange(FOpt, Rec.FOpt::A);
        Rec.SetRange(FBool, true);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add(Rec.Describe());
    end;
}

page 97302 "XA HXB H FB A S00 SR1"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "XA HXB Host";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content) { repeater(R) { field(IdF; Rec.Id) { } } }
        area(FactBoxes) { part(Info; "XA HXB A S00 SR1") { SubPageLink = "Group No." = field(Id); } }
    }
    actions { area(Processing) { action(Fill) { ApplicationArea = All; trigger OnAction() begin Rec.AddRows(); CurrPage.Update(false); end; } } }
}
