// Objects of cross-app fixture A for the TransferFields probe of the record states of a removed source field (tests/al-language/record/transferfields-removed-state/).
// A holds the tables; fixture B extends them with the removed and the live fields. The source table's OnInsert trigger copies the row into a target
// table, by a codeunit that gets the record by var or inline (the route), the way Base Application copies a new customer into a contact.
// local object: the owner app of each field is under test.

enum 65011 "REC TRS Kind"
{
    Extensible = true;
    value(0; One) { }
    value(1; Two) { }
}

// Holds what the OnInsert trigger of the source does: the route (0 codeunit with Rec by var, 1 inline, 2 nothing), the target kind and the call form.
codeunit 65019 "REC TRS Mode"
{
    SingleInstance = true;

    var
        Route: Integer;
        Kind: Integer;
        Arg: Integer;

    procedure SetAll(NewRoute: Integer; NewKind: Integer; NewArg: Integer)
    begin
        Route := NewRoute;
        Kind := NewKind;
        Arg := NewArg;
    end;

    procedure GetRoute(): Integer
    begin
        exit(Route);
    end;

    procedure GetKind(): Integer
    begin
        exit(Kind);
    end;

    procedure GetArg(): Integer
    begin
        exit(Arg);
    end;
}

table 65266 "REC TRS Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Mode: Codeunit "REC TRS Mode";
        Update: Codeunit "REC TRS Update";
        Main: Record "REC TRS Main Tgt";
        C5: Record "REC TRS Tgt Code5";
        C250: Record "REC TRS Tgt Code250";
        T5: Record "REC TRS Tgt Text5";
        T2048: Record "REC TRS Tgt Text2048";
        Live: Record "REC TRS Tgt Live";
        Rem: Record "REC TRS Tgt Removed";
    begin
        case Mode.GetRoute() of
            0:
                Update.InsertNewTarget(Rec);
            1:
                begin
                    case Mode.GetKind() of
                        0:
                            begin
                                Main.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            Main.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            Main."No." := 'K1';
                                            Main.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            Main.TransferFields(Rec, true, true);
                                        end;
                                end;
                                Main.Insert(true);
                            end;
                        1:
                            begin
                                C5.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            C5.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            C5."No." := 'K1';
                                            C5.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            C5.TransferFields(Rec, true, true);
                                        end;
                                end;
                                C5.Insert(true);
                            end;
                        2:
                            begin
                                C250.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            C250.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            C250."No." := 'K1';
                                            C250.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            C250.TransferFields(Rec, true, true);
                                        end;
                                end;
                                C250.Insert(true);
                            end;
                        3:
                            begin
                                T5.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            T5.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            T5."No." := 'K1';
                                            T5.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            T5.TransferFields(Rec, true, true);
                                        end;
                                end;
                                T5.Insert(true);
                            end;
                        4:
                            begin
                                T2048.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            T2048.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            T2048."No." := 'K1';
                                            T2048.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            T2048.TransferFields(Rec, true, true);
                                        end;
                                end;
                                T2048.Insert(true);
                            end;
                        5:
                            begin
                                Live.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            Live.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            Live."No." := 'K1';
                                            Live.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            Live.TransferFields(Rec, true, true);
                                        end;
                                end;
                                Live.Insert(true);
                            end;
                        6:
                            begin
                                Rem.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            Rem.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            Rem."No." := 'K1';
                                            Rem.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            Rem.TransferFields(Rec, true, true);
                                        end;
                                end;
                                Rem.Insert(true);
                            end;
                    end;
                end;
        end;
    end;
}

table 65267 "REC TRS Main Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65268 "REC TRS Tgt Code5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65269 "REC TRS Tgt Code250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65270 "REC TRS Tgt Text5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65016 "REC TRS Tgt Text2048"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65017 "REC TRS Tgt Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65018 "REC TRS Tgt Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

// Copies the source row into the target table of the kind in Mode: Init, TransferFields, Insert(true).
codeunit 65020 "REC TRS Update"
{
    procedure InsertNewTarget(var Src: Record "REC TRS Src")
    var
        Mode: Codeunit "REC TRS Mode";
        Main: Record "REC TRS Main Tgt";
        C5: Record "REC TRS Tgt Code5";
        C250: Record "REC TRS Tgt Code250";
        T5: Record "REC TRS Tgt Text5";
        T2048: Record "REC TRS Tgt Text2048";
        Live: Record "REC TRS Tgt Live";
        Rem: Record "REC TRS Tgt Removed";
    begin
        case Mode.GetKind() of
            0:
                begin
                    Main.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                Main.TransferFields(Src);
                            end;
                        1:
                            begin
                                Main."No." := 'K1';
                                Main.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                Main.TransferFields(Src, true, true);
                            end;
                    end;
                    Main.Insert(true);
                end;
            1:
                begin
                    C5.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                C5.TransferFields(Src);
                            end;
                        1:
                            begin
                                C5."No." := 'K1';
                                C5.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                C5.TransferFields(Src, true, true);
                            end;
                    end;
                    C5.Insert(true);
                end;
            2:
                begin
                    C250.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                C250.TransferFields(Src);
                            end;
                        1:
                            begin
                                C250."No." := 'K1';
                                C250.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                C250.TransferFields(Src, true, true);
                            end;
                    end;
                    C250.Insert(true);
                end;
            3:
                begin
                    T5.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                T5.TransferFields(Src);
                            end;
                        1:
                            begin
                                T5."No." := 'K1';
                                T5.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                T5.TransferFields(Src, true, true);
                            end;
                    end;
                    T5.Insert(true);
                end;
            4:
                begin
                    T2048.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                T2048.TransferFields(Src);
                            end;
                        1:
                            begin
                                T2048."No." := 'K1';
                                T2048.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                T2048.TransferFields(Src, true, true);
                            end;
                    end;
                    T2048.Insert(true);
                end;
            5:
                begin
                    Live.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                Live.TransferFields(Src);
                            end;
                        1:
                            begin
                                Live."No." := 'K1';
                                Live.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                Live.TransferFields(Src, true, true);
                            end;
                    end;
                    Live.Insert(true);
                end;
            6:
                begin
                    Rem.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                Rem.TransferFields(Src);
                            end;
                        1:
                            begin
                                Rem."No." := 'K1';
                                Rem.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                Rem.TransferFields(Src, true, true);
                            end;
                    end;
                    Rem.Insert(true);
                end;
        end;
    end;
}

// ---- round 2 ----

enum 65222 "REC TRS Fixed Kind"
{
    Extensible = false;
    value(0; One) { }
    value(1; Two) { }
}

// Holds what the triggers of the frame tables of round 2 do: the frame (which trigger copies), the operation the runner codeunits run and a key.
codeunit 65225 "REC TRS Frame Mode"
{
    SingleInstance = true;

    var
        Frame: Integer;
        Op: Integer;
        KeyNo: Code[20];

    procedure SetAll(NewFrame: Integer; NewOp: Integer; NewKey: Code[20])
    begin
        Frame := NewFrame;
        Op := NewOp;
        KeyNo := NewKey;
    end;

    procedure GetFrame(): Integer
    begin
        exit(Frame);
    end;

    procedure GetOp(): Integer
    begin
        exit(Op);
    end;

    procedure GetKey(): Code[20]
    begin
        exit(KeyNo);
    end;
}

// The source of the frame cells: its triggers copy Rec or xRec into the main target (stored by the trigger), when the frame says so.
table 65223 "REC TRS Frm Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Mode: Codeunit "REC TRS Frame Mode";
                T: Record "REC TRS Main Tgt";
            begin
                if Mode.GetFrame() = 5 then begin
                    T.Init();
                    T.TransferFields(Rec);
                    T."No." := 'V' + Rec."No.";
                    T.Insert(false);
                end;
            end;
        }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }

    // The Rec of this procedure is the source of TransferFields (round 3, block A).
    procedure PushTo(var Target: Record "REC TRS Frm Tgt")
    begin
        Target.TransferFields(Rec);
    end;

    trigger OnInsert()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        T: Record "REC TRS Main Tgt";
    begin
        if Mode.GetFrame() in [7, 8] then begin
            T.Init();
            T.TransferFields(Rec);
            T.Insert(false);
        end;
    end;

    trigger OnModify()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        Update: Codeunit "REC TRS Modify Update";
        T: Record "REC TRS Main Tgt";
    begin
        case Mode.GetFrame() of
            7:
                Update.OnModify(Rec);
            8:
                begin
                    T.Get(Rec."No.");
                    T.TransferFields(Rec);
                    T.Modify(true);
                end;
            1:
                begin
                    T.Init();
                    T.TransferFields(Rec);
                    T."No." := 'M' + Rec."No.";
                    T.Insert(false);
                end;
            2:
                begin
                    T.Init();
                    T.TransferFields(xRec);
                    T."No." := 'X' + xRec."No.";
                    T.Insert(false);
                end;
        end;
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        T: Record "REC TRS Main Tgt";
    begin
        if Mode.GetFrame() = 3 then begin
            T.Init();
            T.TransferFields(Rec);
            T."No." := 'D' + Rec."No.";
            T.Insert(false);
        end;
    end;

    trigger OnRename()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        T: Record "REC TRS Main Tgt";
    begin
        case Mode.GetFrame() of
            4:
                begin
                    T.Init();
                    T.TransferFields(Rec);
                    T."No." := 'R' + Rec."No.";
                    T.Insert(false);
                end;
            6:
                begin
                    T.Init();
                    T.TransferFields(xRec);
                    T."No." := 'Q' + xRec."No.";
                    T.Insert(false);
                end;
        end;
    end;
}

// Reads the stored target row with Get, transfers the source into it and modifies it, the way the update of a contact from a changed customer does.
codeunit 65236 "REC TRS Modify Update"
{
    procedure OnModify(var Src: Record "REC TRS Frm Src")
    var
        T: Record "REC TRS Main Tgt";
    begin
        T.Get(Src."No.");
        T.TransferFields(Src);
        T.Modify(true);
    end;
}

// The target of the frame cells: its own procedure and triggers call TransferFields from a row of the frame source, when the frame says so.
table 65224 "REC TRS Frm Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Mode: Codeunit "REC TRS Frame Mode";
                Src: Record "REC TRS Frm Src";
            begin
                if Mode.GetFrame() = 13 then begin
                    Src.Get(Mode.GetKey());
                    Rec.TransferFields(Src);
                end;
            end;
        }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }

    procedure Pull(var Src: Record "REC TRS Frm Src")
    begin
        Rec.TransferFields(Src);
    end;

    trigger OnInsert()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        Src: Record "REC TRS Frm Src";
    begin
        if Mode.GetFrame() = 11 then begin
            Src.Get(Mode.GetKey());
            Rec.TransferFields(Src);
        end;
    end;

    trigger OnModify()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        Src: Record "REC TRS Frm Src";
    begin
        if Mode.GetFrame() = 12 then begin
            Src.Get(Mode.GetKey());
            Rec.TransferFields(Src);
        end;
    end;
}

table 65226 "REC TRS Enum Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65227 "REC TRS Enum Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65228 "REC TRS Enum Rem"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

// Own tables: the source and its targets, and the fields of both, are declared in this one app.
table 65229 "REC TRS Own Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
        field(65031; "TRS S11"; Code[10]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65032; "TRS S12"; Code[20]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65033; "TRS S13"; Text[30]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65034; "TRS S14"; Text[140]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65035; "TRS S15"; Text[2048]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(65036; "TRS S16"; Code[100]) { DataClassification = SystemMetadata; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }

    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Mode: Codeunit "REC TRS Mode";
        Update: Codeunit "REC TRS Own Update";
        OC5: Record "REC TRS Own Code5";
        OC250: Record "REC TRS Own Code250";
        OT5: Record "REC TRS Own Text5";
        OT2048: Record "REC TRS Own Text2048";
    begin
        case Mode.GetRoute() of
            0:
                Update.InsertNewTarget(Rec);
            1:
                begin
                    case Mode.GetKind() of
                        1:
                            begin
                                OC5.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            OC5.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            OC5."No." := 'K1';
                                            OC5.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            OC5.TransferFields(Rec, true, true);
                                        end;
                                end;
                                OC5.Insert(true);
                            end;
                        2:
                            begin
                                OC250.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            OC250.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            OC250."No." := 'K1';
                                            OC250.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            OC250.TransferFields(Rec, true, true);
                                        end;
                                end;
                                OC250.Insert(true);
                            end;
                        3:
                            begin
                                OT5.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            OT5.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            OT5."No." := 'K1';
                                            OT5.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            OT5.TransferFields(Rec, true, true);
                                        end;
                                end;
                                OT5.Insert(true);
                            end;
                        4:
                            begin
                                OT2048.Init();
                                case Mode.GetArg() of
                                    0:
                                        begin
                                            OT2048.TransferFields(Rec);
                                        end;
                                    1:
                                        begin
                                            OT2048."No." := 'K1';
                                            OT2048.TransferFields(Rec, false);
                                        end;
                                    2:
                                        begin
                                            OT2048.TransferFields(Rec, true, true);
                                        end;
                                end;
                                OT2048.Insert(true);
                            end;
                    end;
                end;
        end;
    end;
}

table 65230 "REC TRS Own Code5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
        field(65031; "TRS F11"; Code[5]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Code[5]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Code[5]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Code[5]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Code[5]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Code[5]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65231 "REC TRS Own Code250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
        field(65031; "TRS F11"; Code[250]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Code[250]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Code[250]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Code[250]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Code[250]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Code[250]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65232 "REC TRS Own Text5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
        field(65031; "TRS F11"; Text[5]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Text[5]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Text[5]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Text[5]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Text[5]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Text[5]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 65233 "REC TRS Own Text2048"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
        field(65031; "TRS F11"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65032; "TRS F12"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65033; "TRS F13"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65034; "TRS F14"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65035; "TRS F15"; Text[2048]) { DataClassification = SystemMetadata; }
        field(65036; "TRS F16"; Text[2048]) { DataClassification = SystemMetadata; }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 65234 "REC TRS Own Update"
{
    procedure InsertNewTarget(var Src: Record "REC TRS Own Src")
    var
        Mode: Codeunit "REC TRS Mode";
        OC5: Record "REC TRS Own Code5";
        OC250: Record "REC TRS Own Code250";
        OT5: Record "REC TRS Own Text5";
        OT2048: Record "REC TRS Own Text2048";
    begin
        case Mode.GetKind() of
            1:
                begin
                    OC5.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                OC5.TransferFields(Src);
                            end;
                        1:
                            begin
                                OC5."No." := 'K1';
                                OC5.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                OC5.TransferFields(Src, true, true);
                            end;
                    end;
                    OC5.Insert(true);
                end;
            2:
                begin
                    OC250.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                OC250.TransferFields(Src);
                            end;
                        1:
                            begin
                                OC250."No." := 'K1';
                                OC250.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                OC250.TransferFields(Src, true, true);
                            end;
                    end;
                    OC250.Insert(true);
                end;
            3:
                begin
                    OT5.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                OT5.TransferFields(Src);
                            end;
                        1:
                            begin
                                OT5."No." := 'K1';
                                OT5.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                OT5.TransferFields(Src, true, true);
                            end;
                    end;
                    OT5.Insert(true);
                end;
            4:
                begin
                    OT2048.Init();
                    case Mode.GetArg() of
                        0:
                            begin
                                OT2048.TransferFields(Src);
                            end;
                        1:
                            begin
                                OT2048."No." := 'K1';
                                OT2048.TransferFields(Src, false);
                            end;
                        2:
                            begin
                                OT2048.TransferFields(Src, true, true);
                            end;
                    end;
                    OT2048.Insert(true);
                end;
        end;
    end;
}

// A card on the source table of the main cells: the page's own code copies its Rec into the main target, when the frame says so.
page 65235 "REC TRS Src Card"
{
    PageType = Card;
    SourceTable = "REC TRS Src";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Keep; Rec.Keep) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TransferNow)
            {
                ApplicationArea = All;
                Caption = 'Transfer now';

                trigger OnAction()
                var
                    Mode: Codeunit "REC TRS Frame Mode";
                    T: Record "REC TRS Main Tgt";
                begin
                    if Mode.GetFrame() = 22 then begin
                        T.Init();
                        T.TransferFields(Rec);
                        T."No." := 'A' + Rec."No.";
                        if not T.Insert(false) then;
                    end;
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Mode: Codeunit "REC TRS Frame Mode";
        T: Record "REC TRS Main Tgt";
    begin
        if Mode.GetFrame() = 21 then begin
            T.Init();
            T.TransferFields(Rec);
            T."No." := 'G' + Rec."No.";
            if not T.Insert(false) then;
        end;
    end;
}

table 65271 "REC TRS Int Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 65272 "REC TRS Int Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys { key(PK; "Entry No.") { Clustered = true; } }
}
