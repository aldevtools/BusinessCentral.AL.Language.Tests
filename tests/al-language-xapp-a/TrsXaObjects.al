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

table 65010 "REC TRS Src"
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

table 65012 "REC TRS Main Tgt"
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

table 65013 "REC TRS Tgt Code5"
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

table 65014 "REC TRS Tgt Code250"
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

table 65015 "REC TRS Tgt Text5"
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
