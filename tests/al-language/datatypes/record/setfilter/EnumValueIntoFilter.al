// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own enums 71413 and 71414, tables 71415 and 71416, test codeunit 71415
// Probe: every literal asserted below was observed on BC 28.5 (standalone app); other BC versions are checked by the corpus CI matrix.
// Facts: an enum or option value that reaches Record.SetRange or Record.SetFilter through a Variant or FieldRef.Value(), into a Text, Code,
//   Integer or enum field. Sources: 1 Variant(enum), 2 FieldRef.Value() of an enum field, 3 a Variant holding 2, 4 enum variable,
//   5 Option field, 6 Variant(Option field), 7 FieldRef.Value() of an option field, 8 a Variant holding 7.
//   Members: 0 Alpha (no caption), 1 Beta (caption = name), 2 Gamma (caption 'Second one'), 3 Delta (empty caption),
//   4 "With Blank" (no caption), 5 Zeta (ordinal 7, CaptionML ENU 'Zed', DEU 'Zett').
//   Calls, numbered 1 to 5 after the member: SetRange(V), SetRange(V, V), SetRange(V, W) with W the next member, SetFilter('%1', V),
//   SetFilter('Q|%1', V) (999| on an Integer field, 0| on an enum field). Each cell is [GetFilter]count:codes of the rows found.
//   Rows: N<m> holds the member name, C<m> its English caption, O<m> its ordinal (Integer column: N<m> the ordinal of the enum,
//   C<m> 100+m, O<m> 200+m), D5 holds 'Zett', E is blank.
// Not measured: a typed enum variable or Option field into a Text or Code field and a Variant into an enum field do not compile (AL0193);
//   BC 27.5 and 29.0 before this CI run.
// BC versions: 27, 28, 29

enum 71413 "LT EFV Kind"
{
    value(0; Alpha) { }
    value(1; Beta) { Caption = 'Beta'; }
    value(2; Gamma) { Caption = 'Second one'; }
    value(3; Delta) { Caption = ''; }
    value(4; "With Blank") { }
    value(7; Zeta) { CaptionML = ENU = 'Zed', DEU = 'Zett'; }
}

enum 71414 "LT EFV Ord"
{
    value(5; First) { }
    value(9; Second) { Caption = ''; }
}

table 71415 "LT EFV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Txt; Text[100]) { }
        field(3; Cd; Code[20]) { }
        field(4; Int; Integer) { }
        field(5; Kind; Enum "LT EFV Kind") { }
        field(6; Opt; Option)
        {
            OptionMembers = Alpha,Beta,Gamma,Delta,"With Blank",Zeta;
            OptionCaption = 'Alpha,Beta,Second one,,With Blank,Zed';
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 71416 "LT EFV Ord Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Named; Text[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 71415 "LT EFV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure MemberEnum(M: Integer) E: Enum "LT EFV Kind"
    begin
        case M of
            0:
                E := E::Alpha;
            1:
                E := E::Beta;
            2:
                E := E::Gamma;
            3:
                E := E::Delta;
            4:
                E := E::"With Blank";
            5:
                E := E::Zeta;
        end;
    end;

    local procedure MemberName(M: Integer): Text
    begin
        case M of
            0:
                exit('Alpha');
            1:
                exit('Beta');
            2:
                exit('Gamma');
            3:
                exit('Delta');
            4:
                exit('With Blank');
            5:
                exit('Zeta');
        end;
    end;

    local procedure MemberCaption(M: Integer): Text
    begin
        case M of
            2:
                exit('Second one');
            3:
                exit('');
            5:
                exit('Zed');
            else
                exit(MemberName(M));
        end;
    end;

    local procedure MemberRow(M: Integer; var Src: Record "LT EFV Row")
    begin
        Src.Init();
        Src.Kind := MemberEnum(M);
        Src.Opt := M;
    end;

    local procedure Add(C: Code[20]; T: Text; CdValue: Text; I: Integer; M: Integer)
    var
        R: Record "LT EFV Row";
    begin
        MemberRow(M, R);
        R."Code" := C;
        R.Txt := CopyStr(T, 1, 100);
        R.Cd := CopyStr(CdValue, 1, 20);
        R.Int := I;
        R.Insert();
    end;

    local procedure Setup()
    var
        R: Record "LT EFV Row";
        M: Integer;
    begin
        R.DeleteAll();
        for M := 0 to 5 do begin
            Add('N' + Format(M), MemberName(M), MemberName(M), MemberEnum(M).AsInteger(), M);
            Add('C' + Format(M), MemberCaption(M), MemberCaption(M), 100 + M, M);
            Add('O' + Format(M), Format(MemberEnum(M).AsInteger()), Format(MemberEnum(M).AsInteger()), 200 + M, M);
        end;
        Add('D5', 'Zett', 'Zett', 300, 5);
        Add('E', '', '', -1, 0);
    end;

    [TryFunction]
    local procedure ByVariant(var R: Record "LT EFV Row"; Tgt: Integer; Cl: Integer; V: Variant; W: Variant)
    begin
        case Tgt * 10 + Cl of
            11:
                R.SetRange(Txt, V);
            12:
                R.SetRange(Txt, V, V);
            13:
                R.SetRange(Txt, V, W);
            14:
                R.SetFilter(Txt, '%1', V);
            15:
                R.SetFilter(Txt, 'Q|%1', V);
            21:
                R.SetRange(Cd, V);
            22:
                R.SetRange(Cd, V, V);
            23:
                R.SetRange(Cd, V, W);
            24:
                R.SetFilter(Cd, '%1', V);
            25:
                R.SetFilter(Cd, 'Q|%1', V);
            31:
                R.SetRange(Int, V);
            32:
                R.SetRange(Int, V, V);
            33:
                R.SetRange(Int, V, W);
            34:
                R.SetFilter(Int, '%1', V);
            35:
                R.SetFilter(Int, '999|%1', V);
        end;
    end;

    [TryFunction]
    local procedure ByFieldRef(var R: Record "LT EFV Row"; Tgt: Integer; Cl: Integer; F: FieldRef; G: FieldRef)
    begin
        case Tgt * 10 + Cl of
            11:
                R.SetRange(Txt, F.Value());
            12:
                R.SetRange(Txt, F.Value(), F.Value());
            13:
                R.SetRange(Txt, F.Value(), G.Value());
            14:
                R.SetFilter(Txt, '%1', F.Value());
            15:
                R.SetFilter(Txt, 'Q|%1', F.Value());
            21:
                R.SetRange(Cd, F.Value());
            22:
                R.SetRange(Cd, F.Value(), F.Value());
            23:
                R.SetRange(Cd, F.Value(), G.Value());
            24:
                R.SetFilter(Cd, '%1', F.Value());
            25:
                R.SetFilter(Cd, 'Q|%1', F.Value());
            31:
                R.SetRange(Int, F.Value());
            32:
                R.SetRange(Int, F.Value(), F.Value());
            33:
                R.SetRange(Int, F.Value(), G.Value());
            34:
                R.SetFilter(Int, '%1', F.Value());
            35:
                R.SetFilter(Int, '999|%1', F.Value());
            41:
                R.SetRange(Kind, F.Value());
            42:
                R.SetRange(Kind, F.Value(), F.Value());
            43:
                R.SetRange(Kind, F.Value(), G.Value());
            44:
                R.SetFilter(Kind, '%1', F.Value());
            45:
                R.SetFilter(Kind, '0|%1', F.Value());
        end;
    end;

    [TryFunction]
    local procedure ByEnum(var R: Record "LT EFV Row"; Tgt: Integer; Cl: Integer; E: Enum "LT EFV Kind"; G: Enum "LT EFV Kind")
    begin
        case Tgt * 10 + Cl of
            31:
                R.SetRange(Int, E);
            32:
                R.SetRange(Int, E, E);
            33:
                R.SetRange(Int, E, G);
            34:
                R.SetFilter(Int, '%1', E);
            35:
                R.SetFilter(Int, '999|%1', E);
            41:
                R.SetRange(Kind, E);
            42:
                R.SetRange(Kind, E, E);
            43:
                R.SetRange(Kind, E, G);
            44:
                R.SetFilter(Kind, '%1', E);
            45:
                R.SetFilter(Kind, '0|%1', E);
        end;
    end;

    [TryFunction]
    local procedure ByOption(var R: Record "LT EFV Row"; Tgt: Integer; Cl: Integer; var S: Record "LT EFV Row"; var T: Record "LT EFV Row")
    begin
        case Tgt * 10 + Cl of
            31:
                R.SetRange(Int, S.Opt);
            32:
                R.SetRange(Int, S.Opt, S.Opt);
            33:
                R.SetRange(Int, S.Opt, T.Opt);
            34:
                R.SetFilter(Int, '%1', S.Opt);
            35:
                R.SetFilter(Int, '999|%1', S.Opt);
            41:
                R.SetRange(Kind, S.Opt);
            42:
                R.SetRange(Kind, S.Opt, S.Opt);
            43:
                R.SetRange(Kind, S.Opt, T.Opt);
            44:
                R.SetFilter(Kind, '%1', S.Opt);
            45:
                R.SetFilter(Kind, '0|%1', S.Opt);
        end;
    end;

    // Src as in the header; Tgt 1 Txt, 2 Cd, 3 Int, 4 Kind; Cl the call; M the member.
    local procedure Cell(Src: Integer; Tgt: Integer; Cl: Integer; M: Integer): Text
    var
        R: Record "LT EFV Row";
        S: Record "LT EFV Row";
        T: Record "LT EFV Row";
        RR: RecordRef;
        RG: RecordRef;
        F: FieldRef;
        G: FieldRef;
        V: Variant;
        W: Variant;
        E: Enum "LT EFV Kind";
        E2: Enum "LT EFV Kind";
        Ok: Boolean;
        Flt: Text;
        Found: Text;
        N: Integer;
    begin
        MemberRow(M, S);
        MemberRow((M + 1) mod 6, T);
        RR.GetTable(S);
        RG.GetTable(T);
        case Src of
            2, 3:
                begin
                    F := RR.Field(5);
                    G := RG.Field(5);
                end;
            7, 8:
                begin
                    F := RR.Field(6);
                    G := RG.Field(6);
                end;
        end;
        ClearLastError();
        case Src of
            1:
                begin
                    V := MemberEnum(M);
                    W := MemberEnum((M + 1) mod 6);
                    Ok := ByVariant(R, Tgt, Cl, V, W);
                end;
            2, 7:
                Ok := ByFieldRef(R, Tgt, Cl, F, G);
            3, 8:
                begin
                    V := F.Value();
                    W := G.Value();
                    Ok := ByVariant(R, Tgt, Cl, V, W);
                end;
            4:
                begin
                    E := MemberEnum(M);
                    E2 := MemberEnum((M + 1) mod 6);
                    Ok := ByEnum(R, Tgt, Cl, E, E2);
                end;
            5:
                Ok := ByOption(R, Tgt, Cl, S, T);
            6:
                begin
                    V := S.Opt;
                    W := T.Opt;
                    Ok := ByVariant(R, Tgt, Cl, V, W);
                end;
        end;
        if not Ok then
            exit('E{' + GetLastErrorCode() + '}{' + GetLastErrorText() + '}');
        case Tgt of
            1:
                Flt := R.GetFilter(Txt);
            2:
                Flt := R.GetFilter(Cd);
            3:
                Flt := R.GetFilter(Int);
            4:
                Flt := R.GetFilter(Kind);
        end;
        ClearLastError();
        if not Find(R, Found, N) then
            exit('[' + Flt + ']FINDERR{' + GetLastErrorText() + '}');
        exit('[' + Flt + ']' + Format(N) + ':' + Found);
    end;

    [TryFunction]
    local procedure Find(var R: Record "LT EFV Row"; var Found: Text; var N: Integer)
    begin
        Found := '';
        N := 0;
        if R.FindSet() then
            repeat
                N += 1;
                Found += R."Code" + ',';
            until R.Next() = 0;
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Src: Integer; Tgt: Integer; Lang: Integer)
    var
        M: Integer;
        Cl: Integer;
        Old: Integer;
        Line: Text;
    begin
        Setup();
        Old := GlobalLanguage();
        GlobalLanguage(Lang);
        for M := 0 to 5 do begin
            Line := '';
            for Cl := 1 to 5 do
                Line += '~' + Format(M) + '.' + Format(Cl) + '=' + Cell(Src, Tgt, Cl, M);
            Observer.Observe('m' + Format(M), Line);
        end;
        GlobalLanguage(Old);
    end;

    // An enum value from a Variant or FieldRef.Value() into a Text field: the caption, the ordinal for an empty caption.
    local procedure ExpectEnumText(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[Alpha]2:C0,N0,~0.2=[Alpha]2:C0,N0,~0.3=[Alpha..Beta]4:C0,C1,N0,N1,~0.4=[Alpha]2:C0,N0,~0.5=[Q|Alpha]2:C0,N0,');
        Observer.Expect('m1', '~1.1=[Beta]2:C1,N1,~1.2=[Beta]2:C1,N1,~1.3=[Beta..Second one]5:C1,C2,N1,N2,N3,~1.4=[Beta]2:C1,N1,~1.5=[Q|Beta]2:C1,N1,');
        Observer.Expect('m2', '~2.1=[Second one]1:C2,~2.2=[Second one]1:C2,~2.3=[Second one..3]0:~2.4=[Second one]1:C2,~2.5=[Q|Second one]1:C2,');
        Observer.Expect('m3', '~3.1=[3]1:O3,~3.2=[3]1:O3,~3.3=[3..With Blank]12:C0,C1,C2,C4,N0,N1,N2,N3,N4,O3,O4,O5,~3.4=[3]1:O3,~3.5=[Q|3]1:O3,');
        Observer.Expect('m4', '~4.1=[With Blank]2:C4,N4,~4.2=[With Blank]2:C4,N4,~4.3=[With Blank..Zed]3:C4,C5,N4,~4.4=[With Blank]2:C4,N4,~4.5=[Q|With Blank]2:C4,N4,');
        Observer.Expect('m5', '~5.1=[Zed]1:C5,~5.2=[Zed]1:C5,~5.3=[Zed..Alpha]0:~5.4=[Zed]1:C5,~5.5=[Q|Zed]1:C5,');
    end;

    local procedure ExpectEnumCode(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[ALPHA]2:C0,N0,~0.2=[ALPHA]2:C0,N0,~0.3=[ALPHA..BETA]4:C0,C1,N0,N1,~0.4=[ALPHA]2:C0,N0,~0.5=[Q|ALPHA]2:C0,N0,');
        Observer.Expect('m1', '~1.1=[BETA]2:C1,N1,~1.2=[BETA]2:C1,N1,~1.3=[BETA..SECOND ONE]5:C1,C2,N1,N2,N3,~1.4=[BETA]2:C1,N1,~1.5=[Q|BETA]2:C1,N1,');
        Observer.Expect('m2', '~2.1=[SECOND ONE]1:C2,~2.2=[SECOND ONE]1:C2,~2.3=[SECOND ONE..3]0:~2.4=[SECOND ONE]1:C2,~2.5=[Q|SECOND ONE]1:C2,');
        Observer.Expect('m3', '~3.1=[3]1:O3,~3.2=[3]1:O3,~3.3=[3..WITH BLANK]12:C0,C1,C2,C4,N0,N1,N2,N3,N4,O3,O4,O5,~3.4=[3]1:O3,~3.5=[Q|3]1:O3,');
        Observer.Expect('m4', '~4.1=[WITH BLANK]2:C4,N4,~4.2=[WITH BLANK]2:C4,N4,~4.3=[WITH BLANK..ZED]3:C4,C5,N4,~4.4=[WITH BLANK]2:C4,N4,~4.5=[Q|WITH BLANK]2:C4,N4,');
        Observer.Expect('m5', '~5.1=[ZED]1:C5,~5.2=[ZED]1:C5,~5.3=[ZED..ALPHA]0:~5.4=[ZED]1:C5,~5.5=[Q|ZED]1:C5,');
    end;

    // An enum value into an Integer field: the ordinal.
    local procedure ExpectEnumInteger(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[0]1:N0,~0.2=[0]1:N0,~0.3=[0..1]2:N0,N1,~0.4=[0]1:N0,~0.5=[999|0]1:N0,');
        Observer.Expect('m1', '~1.1=[1]1:N1,~1.2=[1]1:N1,~1.3=[1..2]2:N1,N2,~1.4=[1]1:N1,~1.5=[999|1]1:N1,');
        Observer.Expect('m2', '~2.1=[2]1:N2,~2.2=[2]1:N2,~2.3=[2..3]2:N2,N3,~2.4=[2]1:N2,~2.5=[999|2]1:N2,');
        Observer.Expect('m3', '~3.1=[3]1:N3,~3.2=[3]1:N3,~3.3=[3..4]2:N3,N4,~3.4=[3]1:N3,~3.5=[999|3]1:N3,');
        Observer.Expect('m4', '~4.1=[4]1:N4,~4.2=[4]1:N4,~4.3=[4..7]2:N4,N5,~4.4=[4]1:N4,~4.5=[999|4]1:N4,');
        Observer.Expect('m5', '~5.1=[7]1:N5,~5.2=[7]1:N5,~5.3=[7..0]0:~5.4=[7]1:N5,~5.5=[999|7]1:N5,');
    end;

    // An enum value into an enum field: the filter shows the caption, the rows follow the ordinal.
    local procedure ExpectEnumEnum(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[Alpha]4:C0,E,N0,O0,~0.2=[Alpha]4:C0,E,N0,O0,~0.3=[Alpha..Beta]7:C0,C1,E,N0,N1,O0,O1,~0.4=[Alpha]4:C0,E,N0,O0,~0.5=[Alpha|Alpha]4:C0,E,N0,O0,');
        Observer.Expect('m1', '~1.1=[Beta]3:C1,N1,O1,~1.2=[Beta]3:C1,N1,O1,~1.3=[Beta..Second one]6:C1,C2,N1,N2,O1,O2,~1.4=[Beta]3:C1,N1,O1,~1.5=[Alpha|Beta]7:C0,C1,E,N0,N1,O0,O1,');
        Observer.Expect('m2', '~2.1=[Second one]3:C2,N2,O2,~2.2=[Second one]3:C2,N2,O2,~2.3=[Second one..3]6:C2,C3,N2,N3,O2,O3,~2.4=[Second one]3:C2,N2,O2,~2.5=[Alpha|Second one]7:C0,C2,E,N0,N2,O0,O2,');
        Observer.Expect('m3', '~3.1=[3]3:C3,N3,O3,~3.2=[3]3:C3,N3,O3,~3.3=[3..With Blank]6:C3,C4,N3,N4,O3,O4,~3.4=[3]3:C3,N3,O3,~3.5=[Alpha|3]7:C0,C3,E,N0,N3,O0,O3,');
        Observer.Expect('m4', '~4.1=[With Blank]3:C4,N4,O4,~4.2=[With Blank]3:C4,N4,O4,~4.3=[With Blank..Zed]7:C4,C5,D5,N4,N5,O4,O5,~4.4=[With Blank]3:C4,N4,O4,~4.5=[Alpha|With Blank]7:C0,C4,E,N0,N4,O0,O4,');
        Observer.Expect('m5', '~5.1=[Zed]4:C5,D5,N5,O5,~5.2=[Zed]4:C5,D5,N5,O5,~5.3=[Zed..Alpha]0:~5.4=[Zed]4:C5,D5,N5,O5,~5.5=[Alpha|Zed]8:C0,C5,D5,E,N0,N5,O0,O5,');
    end;

    // An option value into an Integer field: the position of the member.
    local procedure ExpectOptionInteger(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[0]1:N0,~0.2=[0]1:N0,~0.3=[0..1]2:N0,N1,~0.4=[0]1:N0,~0.5=[999|0]1:N0,');
        Observer.Expect('m1', '~1.1=[1]1:N1,~1.2=[1]1:N1,~1.3=[1..2]2:N1,N2,~1.4=[1]1:N1,~1.5=[999|1]1:N1,');
        Observer.Expect('m2', '~2.1=[2]1:N2,~2.2=[2]1:N2,~2.3=[2..3]2:N2,N3,~2.4=[2]1:N2,~2.5=[999|2]1:N2,');
        Observer.Expect('m3', '~3.1=[3]1:N3,~3.2=[3]1:N3,~3.3=[3..4]2:N3,N4,~3.4=[3]1:N3,~3.5=[999|3]1:N3,');
        Observer.Expect('m4', '~4.1=[4]1:N4,~4.2=[4]1:N4,~4.3=[4..5]1:N4,~4.4=[4]1:N4,~4.5=[999|4]1:N4,');
        Observer.Expect('m5', '~5.1=[5]0:~5.2=[5]0:~5.3=[5..0]0:~5.4=[5]0:~5.5=[999|5]0:');
    end;

    // An option value into an enum field.
    local procedure ExpectOptionEnum(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[Alpha]4:C0,E,N0,O0,~0.2=[Alpha]4:C0,E,N0,O0,~0.3=[Alpha..Beta]7:C0,C1,E,N0,N1,O0,O1,~0.4=[Alpha]4:C0,E,N0,O0,~0.5=[Alpha|Alpha]4:C0,E,N0,O0,');
        Observer.Expect('m1', '~1.1=[Beta]3:C1,N1,O1,~1.2=[Beta]3:C1,N1,O1,~1.3=[Beta..Second one]6:C1,C2,N1,N2,O1,O2,~1.4=[Beta]3:C1,N1,O1,~1.5=[Alpha|Beta]7:C0,C1,E,N0,N1,O0,O1,');
        Observer.Expect('m2', '~2.1=[Second one]3:C2,N2,O2,~2.2=[Second one]3:C2,N2,O2,~2.3=[Second one..3]6:C2,C3,N2,N3,O2,O3,~2.4=[Second one]3:C2,N2,O2,~2.5=[Alpha|Second one]7:C0,C2,E,N0,N2,O0,O2,');
        Observer.Expect('m3', '~3.1=[3]3:C3,N3,O3,~3.2=[3]3:C3,N3,O3,~3.3=[3..With Blank]6:C3,C4,N3,N4,O3,O4,~3.4=[Delta]3:C3,N3,O3,~3.5=[Alpha|Delta]7:C0,C3,E,N0,N3,O0,O3,');
        Observer.Expect('m4', '~4.1=[With Blank]3:C4,N4,O4,~4.2=[With Blank]3:C4,N4,O4,~4.3=[With Blank..5]3:C4,N4,O4,~4.4=[With Blank]3:C4,N4,O4,~4.5=[Alpha|With Blank]7:C0,C4,E,N0,N4,O0,O4,');
        Observer.Expect('m5', '~5.1=[5]0:~5.2=[5]0:~5.3=[5..Alpha]0:~5.4=[Zed]0:~5.5=[Alpha|Zed]4:C0,E,N0,O0,');
    end;

    // An option value from a Variant or FieldRef.Value() into a Text field: the OptionCaption, the member name for an empty one.
    local procedure ExpectOptionText(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[Alpha]2:C0,N0,~0.2=[Alpha]2:C0,N0,~0.3=[Alpha..Beta]4:C0,C1,N0,N1,~0.4=[Alpha]2:C0,N0,~0.5=[Q|Alpha]2:C0,N0,');
        Observer.Expect('m1', '~1.1=[Beta]2:C1,N1,~1.2=[Beta]2:C1,N1,~1.3=[Beta..Second one]5:C1,C2,N1,N2,N3,~1.4=[Beta]2:C1,N1,~1.5=[Q|Beta]2:C1,N1,');
        Observer.Expect('m2', '~2.1=[Second one]1:C2,~2.2=[Second one]1:C2,~2.3=[Second one..Delta]0:~2.4=[Second one]1:C2,~2.5=[Q|Second one]1:C2,');
        Observer.Expect('m3', '~3.1=[Delta]1:N3,~3.2=[Delta]1:N3,~3.3=[Delta..With Blank]5:C2,C4,N2,N3,N4,~3.4=[Delta]1:N3,~3.5=[Q|Delta]1:N3,');
        Observer.Expect('m4', '~4.1=[With Blank]2:C4,N4,~4.2=[With Blank]2:C4,N4,~4.3=[With Blank..Zed]3:C4,C5,N4,~4.4=[With Blank]2:C4,N4,~4.5=[Q|With Blank]2:C4,N4,');
        Observer.Expect('m5', '~5.1=[Zed]1:C5,~5.2=[Zed]1:C5,~5.3=[Zed..Alpha]0:~5.4=[Zed]1:C5,~5.5=[Q|Zed]1:C5,');
    end;

    local procedure ExpectOptionCode(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[ALPHA]2:C0,N0,~0.2=[ALPHA]2:C0,N0,~0.3=[ALPHA..BETA]4:C0,C1,N0,N1,~0.4=[ALPHA]2:C0,N0,~0.5=[Q|ALPHA]2:C0,N0,');
        Observer.Expect('m1', '~1.1=[BETA]2:C1,N1,~1.2=[BETA]2:C1,N1,~1.3=[BETA..SECOND ONE]5:C1,C2,N1,N2,N3,~1.4=[BETA]2:C1,N1,~1.5=[Q|BETA]2:C1,N1,');
        Observer.Expect('m2', '~2.1=[SECOND ONE]1:C2,~2.2=[SECOND ONE]1:C2,~2.3=[SECOND ONE..DELTA]0:~2.4=[SECOND ONE]1:C2,~2.5=[Q|SECOND ONE]1:C2,');
        Observer.Expect('m3', '~3.1=[DELTA]1:N3,~3.2=[DELTA]1:N3,~3.3=[DELTA..WITH BLANK]5:C2,C4,N2,N3,N4,~3.4=[DELTA]1:N3,~3.5=[Q|DELTA]1:N3,');
        Observer.Expect('m4', '~4.1=[WITH BLANK]2:C4,N4,~4.2=[WITH BLANK]2:C4,N4,~4.3=[WITH BLANK..ZED]3:C4,C5,N4,~4.4=[WITH BLANK]2:C4,N4,~4.5=[Q|WITH BLANK]2:C4,N4,');
        Observer.Expect('m5', '~5.1=[ZED]1:C5,~5.2=[ZED]1:C5,~5.3=[ZED..ALPHA]0:~5.4=[ZED]1:C5,~5.5=[Q|ZED]1:C5,');
    end;

    // Session language 1031: the enum caption comes from CaptionML DEU ('Zett').
    local procedure ExpectEnumTextGerman(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[Alpha]2:C0,N0,~0.2=[Alpha]2:C0,N0,~0.3=[Alpha..Beta]4:C0,C1,N0,N1,~0.4=[Alpha]2:C0,N0,~0.5=[Q|Alpha]2:C0,N0,');
        Observer.Expect('m1', '~1.1=[Beta]2:C1,N1,~1.2=[Beta]2:C1,N1,~1.3=[Beta..Second one]5:C1,C2,N1,N2,N3,~1.4=[Beta]2:C1,N1,~1.5=[Q|Beta]2:C1,N1,');
        Observer.Expect('m2', '~2.1=[Second one]1:C2,~2.2=[Second one]1:C2,~2.3=[Second one..3]0:~2.4=[Second one]1:C2,~2.5=[Q|Second one]1:C2,');
        Observer.Expect('m3', '~3.1=[3]1:O3,~3.2=[3]1:O3,~3.3=[3..With Blank]12:C0,C1,C2,C4,N0,N1,N2,N3,N4,O3,O4,O5,~3.4=[3]1:O3,~3.5=[Q|3]1:O3,');
        Observer.Expect('m4', '~4.1=[With Blank]2:C4,N4,~4.2=[With Blank]2:C4,N4,~4.3=[With Blank..Zett]5:C4,C5,D5,N4,N5,~4.4=[With Blank]2:C4,N4,~4.5=[Q|With Blank]2:C4,N4,');
        Observer.Expect('m5', '~5.1=[Zett]1:D5,~5.2=[Zett]1:D5,~5.3=[Zett..Alpha]0:~5.4=[Zett]1:D5,~5.5=[Q|Zett]1:D5,');
    end;

    local procedure ExpectEnumCodeGerman(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('m0', '~0.1=[ALPHA]2:C0,N0,~0.2=[ALPHA]2:C0,N0,~0.3=[ALPHA..BETA]4:C0,C1,N0,N1,~0.4=[ALPHA]2:C0,N0,~0.5=[Q|ALPHA]2:C0,N0,');
        Observer.Expect('m1', '~1.1=[BETA]2:C1,N1,~1.2=[BETA]2:C1,N1,~1.3=[BETA..SECOND ONE]5:C1,C2,N1,N2,N3,~1.4=[BETA]2:C1,N1,~1.5=[Q|BETA]2:C1,N1,');
        Observer.Expect('m2', '~2.1=[SECOND ONE]1:C2,~2.2=[SECOND ONE]1:C2,~2.3=[SECOND ONE..3]0:~2.4=[SECOND ONE]1:C2,~2.5=[Q|SECOND ONE]1:C2,');
        Observer.Expect('m3', '~3.1=[3]1:O3,~3.2=[3]1:O3,~3.3=[3..WITH BLANK]12:C0,C1,C2,C4,N0,N1,N2,N3,N4,O3,O4,O5,~3.4=[3]1:O3,~3.5=[Q|3]1:O3,');
        Observer.Expect('m4', '~4.1=[WITH BLANK]2:C4,N4,~4.2=[WITH BLANK]2:C4,N4,~4.3=[WITH BLANK..ZETT]5:C4,C5,D5,N4,N5,~4.4=[WITH BLANK]2:C4,N4,~4.5=[Q|WITH BLANK]2:C4,N4,');
        Observer.Expect('m5', '~5.1=[ZETT]1:D5,~5.2=[ZETT]1:D5,~5.3=[ZETT..ALPHA]0:~5.4=[ZETT]1:D5,~5.5=[Q|ZETT]1:D5,');
    end;

    [Test]
    procedure VariantEnum_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 1, 1033);
        ExpectEnumText(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantEnum_IntoCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 2, 1033);
        ExpectEnumCode(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantEnum_IntoInteger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 3, 1033);
        ExpectEnumInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefEnum_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 1, 1033);
        ExpectEnumText(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefEnum_IntoCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 2, 1033);
        ExpectEnumCode(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefEnum_IntoInteger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 3, 1033);
        ExpectEnumInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefEnum_IntoEnum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 4, 1033);
        ExpectEnumEnum(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantFieldRefEnum_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 1, 1033);
        ExpectEnumText(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantFieldRefEnum_IntoCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 2, 1033);
        ExpectEnumCode(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantFieldRefEnum_IntoInt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 3, 1033);
        ExpectEnumInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure EnumVariable_IntoInteger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 3, 1033);
        ExpectEnumInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure EnumVariable_IntoEnum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 4, 4, 1033);
        ExpectEnumEnum(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure OptionField_IntoInteger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 3, 1033);
        ExpectOptionInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure OptionField_IntoEnum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 4, 1033);
        ExpectOptionEnum(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantOption_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, 1, 1033);
        ExpectOptionText(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantOption_IntoCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, 2, 1033);
        ExpectOptionCode(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantOption_IntoInteger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, 3, 1033);
        ExpectOptionInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOption_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 7, 1, 1033);
        ExpectOptionText(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOption_IntoCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 7, 2, 1033);
        ExpectOptionCode(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOption_IntoInteger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 7, 3, 1033);
        ExpectOptionInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOption_IntoEnum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 7, 4, 1033);
        ExpectOptionEnum(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantFieldRefOption_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 8, 1, 1033);
        ExpectOptionText(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantFieldRefOption_IntoCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 8, 2, 1033);
        ExpectOptionCode(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure VariantFieldRefOption_IntoInt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 8, 3, 1033);
        ExpectOptionInteger(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure German_VariantEnum_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 1, 1031);
        ExpectEnumTextGerman(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure German_VariantEnum_IntoCode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 2, 1031);
        ExpectEnumCodeGerman(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure German_FieldRefEnum_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 1, 1031);
        ExpectEnumTextGerman(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure German_VariantOption_IntoText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 6, 1, 1031);
        ExpectOptionText(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure EmptyCaption_FilterIsOrdinal()
    var
        Row: Record "LT EFV Ord Row";
        Observer: Codeunit "Probe Observer";
        V: Variant;
        E: Enum "LT EFV Ord";
    begin
        E := E::Second;
        V := E;
        Row.SetRange(Named, V);
        Observer.Observe('filter', Row.GetFilter(Named));
        Observer.Observe('format', Format(E));
        Observer.Expect('filter', '9');
        Observer.Expect('format', '9');
        Observer.Verify();
    end;
}
