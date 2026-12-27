// Objects of the probe in XRecActsTests.al (al-runner issue 10948): table "LT XAC Row" with its own insert, delete and rename
//   triggers, a table extension with the nine Before/On/After triggers of those operations, and the log, mode, nested-call and
//   worker codeunits. Every trigger runs the act the test armed for its site (once), then logs "<site> x=<xRec K/A/B> r=<Rec K/A/B>".
//   Sites: T.I, T.D, T.R = the table's OnInsert, OnDelete, OnRename; E.BI, E.I, E.AI, E.BD, E.D, E.AD, E.BR, E.R, E.AR = the
//   extension's OnBefore, On and OnAfter triggers of Insert, Delete and Rename.
// Fixtures used: own objects 85030-85034 (this file and XRecActsTests.al).

table 85030 "LT XAC Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; A; Text[10]) { }
        field(3; B; Text[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('T.I');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('T.I');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('T.D');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('T.D');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnRename()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('T.R');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('T.R');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;
}

tableextension 85031 "LT XAC Row Ext" extends "LT XAC Row"
{
    trigger OnBeforeInsert()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.BI');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.BI');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnInsert()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.I');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.I');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnAfterInsert()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.AI');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.AI');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnBeforeDelete()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.BD');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.BD');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.D');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.D');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnAfterDelete()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.AD');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.AD');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnBeforeRename()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.BR');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.BR');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnRename()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.R');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.R');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;

    trigger OnAfterRename()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        Nest: Codeunit "LT XAC Nest";
        Act: Integer;
    begin
        Act := Mode.At('E.AR');
        case Act of
            1: // read xRec.B, then write it
                begin
                    if xRec.B = '' then;
                    xRec.B := 'Z';
                end;
            2: // write xRec.B without a read
                xRec.B := 'Z';
            3: // whole assignment
                xRec := Rec;
            4: // read Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    xRec := Rec;
                end;
            5: // read and write Rec.B, then assign
                begin
                    if Rec.B = '' then;
                    Rec.B := 'W';
                    xRec := Rec;
                end;
            6: // read xRec.B, then assign
                begin
                    if xRec.B = '' then;
                    xRec := Rec;
                end;
            7: // Rename of Rec by var in a codeunit
                Nest.RenameVar(Rec);
            8: // Rename of Rec in the trigger itself
                Rec.Rename('KN');
            9 .. 14: // a nested Insert(false) or Delete(false) in a codeunit
                Nest.Run(Act, Rec);
        end;
        Log.Site('E.AR');
        Log.Put(' x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
    end;
}

codeunit 85030 "LT XAC Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure Site(Name: Text)
    begin
        Lines.Add(Name);
    end;

    procedure Put(Value: Text)
    begin
        Lines.Set(Lines.Count(), Lines.Get(Lines.Count()) + Value);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;
}

codeunit 85031 "LT XAC Mode"
{
    SingleInstance = true;

    var
        Setup: Integer;
        Ins: Boolean;
        ActSite: Text;
        ActNo: Integer;

    procedure Arm(NewSetup: Integer; NewIns: Boolean; NewSite: Text; NewAct: Integer)
    begin
        Setup := NewSetup;
        Ins := NewIns;
        ActSite := NewSite;
        ActNo := NewAct;
    end;

    procedure GetSetup(): Integer
    begin
        exit(Setup);
    end;

    procedure GetIns(): Boolean
    begin
        exit(Ins);
    end;

    // The act fires once, so the triggers of a nested statement do not run it again.
    procedure At(Site: Text): Integer
    var
        N: Integer;
    begin
        if Site <> ActSite then
            exit(0);
        N := ActNo;
        ActNo := 0;
        exit(N);
    end;
}

codeunit 85032 "LT XAC Nest"
{
    procedure RenameVar(var R: Record "LT XAC Row")
    begin
        R.Rename('KN');
    end;

    procedure Run(Act: Integer; var R: Record "LT XAC Row")
    var
        L: Record "LT XAC Row";
        O: Record "LT XAC Row";
        Log: Codeunit "LT XAC Log";
    begin
        case Act of
            9: // Insert(false) on the trigger's record by var
                R.Insert(false);
            10: // Insert(false) on a local copy of it
                begin
                    L.Copy(R);
                    L.Insert(false);
                end;
            11: // Delete(false) of row K2 on a copied local record
                begin
                    O.Get('K2');
                    L.Copy(O);
                    L.Delete(false);
                end;
            12: // Delete(false) of row K2 on a partially loaded local record
                begin
                    L.SetLoadFields(A);
                    L.Get('K2');
                    L.Delete(false);
                end;
            13: // Insert(false) of a partially loaded local record under the trigger record's key
                begin
                    L.SetLoadFields(A);
                    L.Get('K2');
                    L.K := R.K;
                    L.Insert(false);
                end;
            14: // Delete(false) on the trigger's record by var
                R.Delete(false);
        end;
        Log.Site('N ok'); // the nested statement returned
    end;
}

codeunit 85033 "LT XAC Worker"
{
    trigger OnRun()
    var
        Mode: Codeunit "LT XAC Mode";
        Log: Codeunit "LT XAC Log";
        R: Record "LT XAC Row";
        O: Record "LT XAC Row";
    begin
        case Mode.GetSetup() of
            1: // partial: SetLoadFields(A) and Get
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                end;
            2: // full: Get
                R.Get('K1');
            3: // copied: Copy of a full record
                begin
                    O.Get('K1');
                    R.Copy(O);
                end;
            4: // fresh: never read
                R.A := 'a9';
        end;
        if Mode.GetIns() then begin
            R.K := 'K9';
            R.Insert(true);
        end else
            R.Delete(true);
        Log.Site('ret');
        Log.Put(' r=');
        Log.Put(R.K);
        Log.Put('/');
        Log.Put(R.A);
        Log.Put('/');
        Log.Put(R.B);
    end;
}
