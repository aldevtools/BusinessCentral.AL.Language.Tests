// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of XRecProcTests.Codeunit.al. Every read logs No./Name/Mode of the xRec (or Rec) it sees.

table 89201 "LT XTP Line"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; Mode; Integer)
        {
            trigger OnValidate()
            var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
            begin
                if S.Turn('TV') then begin
                    S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
                    S.N('TV', xRec."No.", xRec.Name, xRec.Mode);
                    case true of
                        S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                        S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                        S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                        S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                        S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                        S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                        S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                        S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                        S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                        S.Is('cu'): begin Cu.Read(Rec); end;
                        S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                        S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('deep'): begin Oth.Deep(Rec); end;
                        S.Is('ev'): begin Cu.Raise(Rec); end;
                        S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                        S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                        S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                        S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                        S.Is('ifc'): begin Cu.Iface(Rec); end;
                        S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                        S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                        S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oth'): begin Oth.ReadLine(Rec); end;
                        S.Is('own'): begin BaseRead(); end;
                        S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                        S.Is('rec'): begin Rec.BaseRead(); end;
                        S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                        S.Is('si'): begin SI.Read(Rec); end;
                        S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                        S.Is('write'): begin Cu.Write(Rec); end;
                        S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                        S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
                    end;
                    S.N('TV>', xRec."No.", xRec.Name, xRec.Mode);
                end else if S.Nested() then begin
                    S.N('inTV', xRec."No.", xRec.Name, xRec.Mode);
                    Cu.Pass(Rec, xRec);
                end;
            end;

        }
        field(4; Qty; Integer)
        {
            trigger OnValidate()
            var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
            begin
                if S.Turn('TQ') then begin
                    S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
                    S.N('TQ', xRec."No.", xRec.Name, xRec.Mode);
                    case true of
                        S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                        S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                        S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                        S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                        S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                        S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                        S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                        S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                        S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                        S.Is('cu'): begin Cu.Read(Rec); end;
                        S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                        S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('deep'): begin Oth.Deep(Rec); end;
                        S.Is('ev'): begin Cu.Raise(Rec); end;
                        S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                        S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                        S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                        S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                        S.Is('ifc'): begin Cu.Iface(Rec); end;
                        S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                        S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                        S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oth'): begin Oth.ReadLine(Rec); end;
                        S.Is('own'): begin BaseRead(); end;
                        S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                        S.Is('rec'): begin Rec.BaseRead(); end;
                        S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                        S.Is('si'): begin SI.Read(Rec); end;
                        S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                        S.Is('write'): begin Cu.Write(Rec); end;
                        S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                        S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
                    end;
                    S.N('TQ>', xRec."No.", xRec.Name, xRec.Mode);
                end else if S.Nested() then begin
                    S.N('inTQ', xRec."No.", xRec.Name, xRec.Mode);
                    Cu.Pass(Rec, xRec);
                end;
            end;

        }
        field(5; Plain; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('TI') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('TI', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin BaseRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('TI>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inTI', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnModify()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('TM') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('TM', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin BaseRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('TM>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inTM', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnDelete()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('TD') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('TD', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin BaseRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('TD>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inTD', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnRename()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('TN') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('TN', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin BaseRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('TN>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inTN', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    procedure BaseRead()
    var
        S: Codeunit "LT XTP State";
    begin
        S.N('b', xRec."No.", xRec.Name, xRec.Mode);
    end;

    procedure BaseWrite()
    var
        S: Codeunit "LT XTP State";
    begin
        S.N('w', xRec."No.", xRec.Name, xRec.Mode);
        xRec.Name := 'WRI';
    end;

    procedure BaseAct(What: Integer)
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        Cu.Act(What);
    end;

    procedure ChainAct(What: Integer)
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        Cu.ChainAct(What);
    end;

    procedure RaiseOwn()
    begin
        OnRead(Rec);
    end;

    procedure Prep(What: Integer)
    begin
        if What = 1 then begin
            Init();
            "No." := 'LOC';
        end else
            Get('B');
        Name := 'LBUF';
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRead(var Line: Record "LT XTP Line")
    begin
    end;
}

tableextension 89200 "LT XTP Line Ext" extends "LT XTP Line"
{
    fields
    {
        modify(Mode)
        {
            trigger OnAfterValidate()
            var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
            begin
                if S.Turn('EV') then begin
                    S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
                    S.N('EV', xRec."No.", xRec.Name, xRec.Mode);
                    case true of
                        S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                        S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                        S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                        S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                        S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                        S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                        S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                        S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                        S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                        S.Is('cu'): begin Cu.Read(Rec); end;
                        S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                        S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('deep'): begin Oth.Deep(Rec); end;
                        S.Is('ev'): begin Cu.Raise(Rec); end;
                        S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                        S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                        S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                        S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                        S.Is('ifc'): begin Cu.Iface(Rec); end;
                        S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                        S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                        S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oth'): begin Oth.ReadLine(Rec); end;
                        S.Is('own'): begin ExtRead(); end;
                        S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                        S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                        S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                        S.Is('si'): begin SI.Read(Rec); end;
                        S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                        S.Is('write'): begin Cu.Write(Rec); end;
                        S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                        S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
                    end;
                    S.N('EV>', xRec."No.", xRec.Name, xRec.Mode);
                end else if S.Nested() then begin
                    S.N('inEV', xRec."No.", xRec.Name, xRec.Mode);
                    Cu.Pass(Rec, xRec);
                end;
            end;

        }
        field(89200; ExtF; Integer)
        {
            trigger OnValidate()
            var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
            begin
                if S.Turn('XV') then begin
                    S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
                    S.N('XV', xRec."No.", xRec.Name, xRec.Mode);
                    case true of
                        S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                        S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                        S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                        S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                        S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                        S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                        S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                        S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                        S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                        S.Is('cu'): begin Cu.Read(Rec); end;
                        S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                        S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('deep'): begin Oth.Deep(Rec); end;
                        S.Is('ev'): begin Cu.Raise(Rec); end;
                        S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                        S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                        S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                        S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                        S.Is('ifc'): begin Cu.Iface(Rec); end;
                        S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                        S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                        S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                        S.Is('oth'): begin Oth.ReadLine(Rec); end;
                        S.Is('own'): begin ExtRead(); end;
                        S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                        S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                        S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                        S.Is('si'): begin SI.Read(Rec); end;
                        S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                        S.Is('write'): begin Cu.Write(Rec); end;
                        S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                        S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
                    end;
                    S.N('XV>', xRec."No.", xRec.Name, xRec.Mode);
                end else if S.Nested() then begin
                    S.N('inXV', xRec."No.", xRec.Name, xRec.Mode);
                    Cu.Pass(Rec, xRec);
                end;
            end;

        }
    }

    trigger OnBeforeInsert()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EBI') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EBI', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EBI>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEBI', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnInsert()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EOI') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EOI', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EOI>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEOI', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnAfterInsert()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EAI') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EAI', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EAI>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEAI', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnBeforeModify()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EBM') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EBM', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EBM>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEBM', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnAfterModify()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EAM') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EAM', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EAM>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEAM', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnBeforeDelete()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EBD') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EBD', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EBD>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEBD', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnAfterDelete()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EAD') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EAD', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EAD>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEAD', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    trigger OnAfterRename()
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('EAN') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('EAN', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('EAN>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inEAN', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    procedure ExtRead()
    var
        S: Codeunit "LT XTP State";
    begin
        S.N('e', xRec."No.", xRec.Name, xRec.Mode);
    end;

    procedure ExtPassOn()
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        Cu.Pass(Rec, xRec);
    end;

    procedure ExtActP(What: Integer)
    var
        Oth: Record "LT XTP Other";
    begin
        Oth.Act(What);
    end;
}

table 89202 "LT XTP Other"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Go; Integer)
        {
            trigger OnValidate()
            var
                Drv: Codeunit "LT XTP Driver";
            begin
                Drv.Op();
            end;
        }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Drv: Codeunit "LT XTP Driver";
    begin
        Drv.Op();
    end;

    procedure ReadLine(var L: Record "LT XTP Line")
    begin
        L.BaseRead();
        L.ExtRead();
    end;

    procedure Deep(var L: Record "LT XTP Line")
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        Cu.Raise2(L);
    end;

    procedure Act(What: Integer)
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        Cu.Act(What);
    end;

    procedure DeepAct(What: Integer)
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        Cu.RaiseAct(What);
    end;
}

interface "LT XTP IRead"
{
    procedure Read(var L: Record "LT XTP Line");
    procedure Act(What: Integer);
}

codeunit 89200 "LT XTP Cu" implements "LT XTP IRead"
{
    procedure Read(var L: Record "LT XTP Line")
    begin
        L.BaseRead();
        L.ExtRead();
    end;

    procedure ReadVal(L: Record "LT XTP Line")
    begin
        L.BaseRead();
        L.ExtRead();
    end;

    procedure Pass(var L: Record "LT XTP Line"; var X: Record "LT XTP Line")
    var
        S: Codeunit "LT XTP State";
    begin
        S.N('p', X."No.", X.Name, X.Mode);
        L.BaseRead();
        L.ExtRead();
    end;

    procedure ExtPass(var L: Record "LT XTP Line")
    begin
        L.ExtPassOn();
    end;

    procedure Write(var L: Record "LT XTP Line")
    begin
        L.BaseWrite();
        L.BaseRead();
        L.ExtRead();
    end;

    [TryFunction]
    procedure TryRead(var L: Record "LT XTP Line")
    begin
        L.BaseRead();
        L.ExtRead();
    end;

    [TryFunction]
    procedure TryAct(What: Integer)
    begin
        Act(What);
    end;

    procedure Iface(var L: Record "LT XTP Line")
    var
        This: Codeunit "LT XTP Cu";
        I: Interface "LT XTP IRead";
    begin
        I := This;
        I.Read(L);
    end;

    procedure IfaceAct(What: Integer)
    var
        This: Codeunit "LT XTP Cu";
        I: Interface "LT XTP IRead";
    begin
        I := This;
        I.Act(What);
    end;

    procedure ChainAct(What: Integer)
    var
        Oth: Record "LT XTP Other";
    begin
        Oth.Act(What);
    end;

    procedure ExtAct(var L: Record "LT XTP Line"; What: Integer)
    begin
        L.ExtActP(What);
    end;

    procedure Raise(var L: Record "LT XTP Line")
    begin
        OnCuRead(L);
    end;

    procedure Raise2(var L: Record "LT XTP Line")
    begin
        OnCuDeep(L);
    end;

    procedure RaiseMan(var L: Record "LT XTP Line")
    var
        Man: Codeunit "LT XTP Man Sub";
    begin
        BindSubscription(Man);
        OnCuMan(L);
        UnbindSubscription(Man);
    end;

    procedure RaiseAct(What: Integer)
    begin
        OnCuAct(What);
    end;

    procedure Act(What: Integer)
    var
        S: Codeunit "LT XTP State";
        Loc: Record "LT XTP Line";
    begin
        Loc.Prep(What);
        S.Nest(true);
        case What of
            1: Loc.Insert(true);
            2: Loc.Modify(true);
            3: Loc.Delete(true);
            4: Loc.Validate(Qty, 7);
        end;
        S.Nest(false);
    end;

    procedure Nest(var L: Record "LT XTP Line"; What: Integer)
    var
        S: Codeunit "LT XTP State";
        From: Record "LT XTP Line";
    begin
        L.BaseRead();
        L.Name := 'CHG';
        S.Nest(true);
        case What of
            1: L.Validate(Qty, 9);
            2: L.Modify(true);
            3: L.Modify(false);
            4: L.Get(L."No.");
            5: L.Init();
            6: L.Name := 'SET';
            7: L.Validate(ExtF, 9);
            8: begin From.Get('B'); L.TransferFields(From, false); end;
            9: L.Validate(Mode, 9);
        end;
        S.Nest(false);
        L.BaseRead();
        L.ExtRead();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCuRead(var Line: Record "LT XTP Line")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCuDeep(var Line: Record "LT XTP Line")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCuMan(var Line: Record "LT XTP Line")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCuAct(What: Integer)
    begin
    end;
}

codeunit 89201 "LT XTP Run"
{
    TableNo = "LT XTP Line";

    trigger OnRun()
    begin
        Rec.BaseRead();
        Rec.ExtRead();
    end;
}

codeunit 89226 "LT XTP Single"
{
    SingleInstance = true;

    procedure Read(var L: Record "LT XTP Line")
    begin
        L.BaseRead();
        L.ExtRead();
    end;
}

codeunit 89227 "LT XTP Man Sub"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XTP Cu", 'OnCuMan', '', false, false)]
    local procedure DoOnMan(var Line: Record "LT XTP Line")
    begin
        Line.BaseRead();
        Line.ExtRead();
    end;
}

codeunit 89228 "LT XTP Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XTP Cu", 'OnCuRead', '', false, false)]
    local procedure DoOnCuRead(var Line: Record "LT XTP Line")
    begin
        Line.BaseRead();
        Line.ExtRead();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XTP Cu", 'OnCuDeep', '', false, false)]
    local procedure DoOnCuDeep(var Line: Record "LT XTP Line")
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        if Cu.TryRead(Line) then;
        Cu.ExtPass(Line);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XTP Cu", 'OnCuAct', '', false, false)]
    local procedure DoOnCuAct(What: Integer)
    var
        Cu: Codeunit "LT XTP Cu";
    begin
        Cu.Act(What);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnRead', '', false, false)]
    local procedure DoOnRead(var Line: Record "LT XTP Line")
    begin
        Line.BaseRead();
        Line.ExtRead();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XTP Driver", 'OnOp', '', false, false)]
    local procedure DoOnOp()
    var
        Drv: Codeunit "LT XTP Driver";
    begin
        Drv.Op();
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnAfterValidateEvent', 'Mode', false, false)]
    local procedure DoSV(var Rec: Record "LT XTP Line"; var xRec: Record "LT XTP Line"; CurrFieldNo: Integer)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SV') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('SV', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('SV>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inSV', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnBeforeValidateEvent', 'Mode', false, false)]
    local procedure DoSBV(var Rec: Record "LT XTP Line"; var xRec: Record "LT XTP Line"; CurrFieldNo: Integer)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SBV') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('SBV', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('SBV>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inSBV', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnAfterValidateEvent', 'ExtF', false, false)]
    local procedure DoSX(var Rec: Record "LT XTP Line"; var xRec: Record "LT XTP Line"; CurrFieldNo: Integer)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SX') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('SX', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('SX>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inSX', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnAfterValidateEvent', 'Plain', false, false)]
    local procedure DoSP(var Rec: Record "LT XTP Line"; var xRec: Record "LT XTP Line"; CurrFieldNo: Integer)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SP') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('SP', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('SP>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inSP', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnBeforeInsertEvent', '', false, false)]
    local procedure DoSBI(var Rec: Record "LT XTP Line"; RunTrigger: Boolean)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SBI') then begin
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
        end else if S.Nested() then begin
            Cu.Read(Rec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure DoSI(var Rec: Record "LT XTP Line"; RunTrigger: Boolean)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SI') then begin
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
        end else if S.Nested() then begin
            Cu.Read(Rec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnAfterModifyEvent', '', false, false)]
    local procedure DoSM(var Rec: Record "LT XTP Line"; var xRec: Record "LT XTP Line"; RunTrigger: Boolean)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SM') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('SM', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('SM>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inSM', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnAfterDeleteEvent', '', false, false)]
    local procedure DoSD(var Rec: Record "LT XTP Line"; RunTrigger: Boolean)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SD') then begin
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
        end else if S.Nested() then begin
            Cu.Read(Rec);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XTP Line", 'OnAfterRenameEvent', '', false, false)]
    local procedure DoSN(var Rec: Record "LT XTP Line"; var xRec: Record "LT XTP Line"; RunTrigger: Boolean)
    var
        S: Codeunit "LT XTP State";
        Cu: Codeunit "LT XTP Cu";
        SI: Codeunit "LT XTP Single";
        Oth: Record "LT XTP Other";
        Loc: Record "LT XTP Line";
    begin
        if S.Turn('SN') then begin
            S.N('rec', Rec."No.", Rec.Name, Rec.Mode);
            S.N('SN', xRec."No.", xRec.Name, xRec.Mode);
            case true of
                S.Is('cGet'): begin Cu.Nest(Rec, 4); end;
                S.Is('cI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(1); Cu.Read(Rec); end;
                S.Is('cInit'): begin Cu.Nest(Rec, 5); end;
                S.Is('cM'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.Act(2); Cu.Read(Rec); end;
                S.Is('cMF'): begin Cu.Nest(Rec, 3); end;
                S.Is('cSet'): begin Cu.Nest(Rec, 6); end;
                S.Is('cTF'): begin Cu.Nest(Rec, 8); end;
                S.Is('cVM'): begin Cu.Nest(Rec, 9); end;
                S.Is('cVQ'): begin Cu.Nest(Rec, 1); end;
                S.Is('cu'): begin Cu.Read(Rec); end;
                S.Is('cuval'): begin Cu.ReadVal(Rec); end;
                S.Is('dI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Loc.Prep(1); S.Nest(true); Loc.Insert(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('deep'): begin Oth.Deep(Rec); end;
                S.Is('ev'): begin Cu.Raise(Rec); end;
                S.Is('evman'): begin Cu.RaiseMan(Rec); end;
                S.Is('extpass'): begin Cu.ExtPass(Rec); end;
                S.Is('hI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.Act(1); Cu.Read(Rec); end;
                S.Is('iI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.IfaceAct(1); Cu.Read(Rec); end;
                S.Is('ifc'): begin Cu.Iface(Rec); end;
                S.Is('kI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(1); Cu.Read(Rec); end;
                S.Is('kV'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Rec.ChainAct(4); Cu.Read(Rec); end;
                S.Is('oMT'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Modify(true); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oVQ'): begin Rec.BaseRead(); Rec.Name := 'CHG'; S.Nest(true); Rec.Validate(Qty, 9); S.Nest(false); Cu.Read(Rec); end;
                S.Is('oth'): begin Oth.ReadLine(Rec); end;
                S.Is('own'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('pass'): begin Cu.Pass(Rec, xRec); end;
                S.Is('rec'): begin Rec.BaseRead(); Rec.ExtRead(); end;
                S.Is('run'): begin Codeunit.Run(Codeunit::"LT XTP Run", Rec); end;
                S.Is('si'): begin SI.Read(Rec); end;
                S.Is('try'): begin if Cu.TryRead(Rec) then; end;
                S.Is('write'): begin Cu.Write(Rec); end;
                S.Is('xI'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Cu.ExtAct(Rec, 1); Cu.Read(Rec); end;
                S.Is('zD'): begin Rec.BaseRead(); Rec.Name := 'CHG'; Oth.DeepAct(3); Cu.Read(Rec); end;
            end;
            S.N('SN>', xRec."No.", xRec.Name, xRec.Mode);
        end else if S.Nested() then begin
            S.N('inSN', xRec."No.", xRec.Name, xRec.Mode);
            Cu.Pass(Rec, xRec);
        end;
    end;

}

codeunit 89229 "LT XTP State"
{
    SingleInstance = true;

    var
        Log, Place, Route, Oper, Source : Text;
        Taken, InNest, Skipping : Boolean;

    procedure Start(NewOper: Text; NewPlace: Text; NewRoute: Text; NewSource: Text)
    begin
        Log := '';
        Oper := NewOper;
        Place := NewPlace;
        Route := NewRoute;
        Source := NewSource;
        Taken := false;
        InNest := false;
    end;

    procedure Oper_(): Text
    begin
        exit(Oper);
    end;

    procedure Source_(): Text
    begin
        exit(Source);
    end;

    procedure Turn(P: Text): Boolean
    begin
        if Skipping or Taken or (P <> Place) then
            exit(false);
        Taken := true;
        exit(true);
    end;

    procedure Skip(On: Boolean)
    begin
        Skipping := On;
    end;

    procedure Is(R: Text): Boolean
    begin
        exit(R = Route);
    end;

    procedure ActNo(): Integer
    begin
        exit(StrPos('IMDV', CopyStr(Route, 2, 1)));
    end;

    procedure Nest(On: Boolean)
    begin
        InNest := On;
        if On then
            Log += ' <'
        else
            Log += ' >';
    end;

    procedure Nested(): Boolean
    begin
        exit(InNest);
    end;

    procedure N(Tag: Text; No: Code[20]; Name: Text; Mode: Integer)
    begin
        Log += StrSubstNo(' %1{%2/%3/%4}', Tag, No, Name, Mode);
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;
}

codeunit 89230 "LT XTP Driver"
{
    trigger OnRun()
    begin
        Op();
    end;

    [TryFunction]
    procedure TryOp()
    begin
        Op();
    end;

    procedure RaiseOp()
    begin
        OnOp();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOp()
    begin
    end;

    procedure Op()
    var
        S: Codeunit "LT XTP State";
        L: Record "LT XTP Line";
        From: Record "LT XTP Line";
        Codes: List of [Code[20]];
        C: Code[20];
    begin
        case S.Source_() of
            'std':
                if S.Oper_() = 'I' then
                    Fill(L)
                else begin
                    L.Get('A');
                    L.Name := 'BUF';
                    L.Mode := 2;
                end;
            'fresh':
                Fill(L);
            'loop':
                begin
                    Codes.Add('N1');
                    Codes.Add('N2');
                    From.Get('B');
                    foreach C in Codes do begin
                        L.Init();
                        L.TransferFields(From);
                        L."No." := C;
                        if C = 'N1' then begin
                            S.Skip(true);
                            L.Insert(true);
                            S.Skip(false);
                        end;
                    end;
                end;
            'asg':
                begin
                    From.Get('A');
                    L := From;
                    L.Name := 'BUF';
                    if S.Oper_() = 'I' then
                        L."No." := 'N';
                end;
            'find':
                begin
                    L.SetRange(Name, 'ROW');
                    L.FindFirst();
                    if S.Oper_() = 'I' then
                        L."No." := 'N';
                end;
            'temp':
                begin
                    OpTemp();
                    exit;
                end;
        end;
        OnVar(L);
    end;

    local procedure OpTemp()
    var
        S: Codeunit "LT XTP State";
        T: Record "LT XTP Line" temporary;
    begin
        T."No." := 'A';
        T.Name := 'TROW';
        T.Mode := 1;
        T.Insert(false);
        T.Name := 'TBUF';
        T.Mode := 2;
        if S.Oper_() = 'I' then
            T."No." := 'N';
        OnVar(T);
    end;

    local procedure Fill(var L: Record "LT XTP Line")
    begin
        L.Init();
        L."No." := 'N';
        L.Name := 'BUF';
        L.Mode := 2;
    end;

    procedure OnVar(var L: Record "LT XTP Line")
    var
        S: Codeunit "LT XTP State";
    begin
        case S.Oper_() of
            'V': L.Validate(Mode, 5);
            'X': L.Validate(ExtF, 5);
            'P': L.Validate(Plain, 5);
            'I': L.Insert(true);
            'M': L.Modify(true);
            'D': L.Delete(true);
            'N': L.Rename('R');
        end;
        S.Nest(false);
        L.BaseRead();
    end;
}

page 89200 "LT XTP Card"
{
    PageType = Card;
    SourceTable = "LT XTP Other";
    layout { area(Content) { field(No; Rec."No.") { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Drv: Codeunit "LT XTP Driver";
                begin
                    Drv.Op();
                end;
            }
        }
    }
}
