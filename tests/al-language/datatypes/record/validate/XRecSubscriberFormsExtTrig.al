// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: none; own objects 85123..85141 (XRF Row and its table extension, XRF Child, XRF Log, the subscriber codeunits
//   XRF Subs *, XRF Modify Subs, XRF Card, XRF Help and the three XRF Tests * codeunits)
// local object: the field kinds, the subscriber forms and the callers of the Validate are what is under test.
// Cells of the field kind "Ext Trig": every subscriber form of the fixtures file, the callers and the record states below.
// Cells (rows of the tests files, one test per field and record state):
//   - after its own Insert: Validate(Field, Value) from the test codeunit, and Validate(Field) after an assignment (insert1),
//     FieldRef.Validate (fref), the write of a TestPage control (ctrl), a page action (act), a subscriber of OnAfterModifyEvent
//     (modsub) and the same after an earlier Modify() without trigger (modsub2);
//   - a record after Get, never inserted (fresh), temporary, after FindFirst;
//   - after its own Insert and one, two or three Renames of its key (rename1..3), and one Rename of a key a related row of
//     another table points to (rename_rel);
//   - after its own Insert and one or two Modify() calls (ins_modify, ins_modify2); after another variable modified (ins_other_modify)
//     or deleted (ins_other_delete) the stored row, and after an own Modify() that found no row (ins_modfail, `if R.Modify() then;`);
//   - the temporary record after Insert and one, two or three Renames (temp_rename1..3), one or two Modify() calls (temp_modify,
//     temp_modify2) and a Modify() of a row another copy of the temporary table deleted (temp_modfail);
//   - the OnBeforeValidateEvent fields (name ends in B): Validate(Field, Value) and Validate(Field) after Insert.
// Facts (measured on BC 27.5, 28.5 and 29.0, identical): in every cell, for every field kind and subscriber form, the subscriber
//   (when it declares xRec), the table procedure and the table extension procedure read the same xRec: the before-image of the
//   Validate that runs, the record variable as it was when the Validate started (its unsaved assignments, its own key after
//   Renames), not the stored row and not the Rec after the Validate. Validate(Field) after an assignment shows the assigned
//   value in xRec as well. No Insert, Modify, Rename or write of another variable changes that. A Rename to a key that exists
//   raises 'The record in table ... already exists' also in the `if R.Rename(..) then;` form (not a cell).
// BC versions: 27.5, 28.5, 29.0
codeunit 85137 "XRF Tests Ext Trig"
{
    Subtype = Test;

    var
        H: Codeunit "XRF Help";

    local procedure ValidateTwoArguments(var R: Record "XRF Row"; F: Text)
    begin
        case F of
            'TR':
                R.Validate("TR", 'f1');
            'T2':
                R.Validate("T2", 'f1');
            'T3':
                R.Validate("T3", 'f1');
            'TSR':
                R.Validate("TSR", 'f1');
            'TS2':
                R.Validate("TS2", 'f1');
            'TS3':
                R.Validate("TS3", 'f1');
            'TRB':
                R.Validate("TRB", 'f1');
            'T2B':
                R.Validate("T2B", 'f1');
            'T3B':
                R.Validate("T3B", 'f1');
            'TSRB':
                R.Validate("TSRB", 'f1');
            'TS2B':
                R.Validate("TS2B", 'f1');
            'TS3B':
                R.Validate("TS3B", 'f1');
        end;
    end;

    local procedure ValidateOneArgument(var R: Record "XRF Row"; F: Text)
    begin
        case F of
            'TR':
                begin
                    R."TR" := 'f1';
                    R.Validate("TR");
                end;
            'T2':
                begin
                    R."T2" := 'f1';
                    R.Validate("T2");
                end;
            'T3':
                begin
                    R."T3" := 'f1';
                    R.Validate("T3");
                end;
            'TSR':
                begin
                    R."TSR" := 'f1';
                    R.Validate("TSR");
                end;
            'TS2':
                begin
                    R."TS2" := 'f1';
                    R.Validate("TS2");
                end;
            'TS3':
                begin
                    R."TS3" := 'f1';
                    R.Validate("TS3");
                end;
            'TRB':
                begin
                    R."TRB" := 'f1';
                    R.Validate("TRB");
                end;
            'T2B':
                begin
                    R."T2B" := 'f1';
                    R.Validate("T2B");
                end;
            'T3B':
                begin
                    R."T3B" := 'f1';
                    R.Validate("T3B");
                end;
            'TSRB':
                begin
                    R."TSRB" := 'f1';
                    R.Validate("TSRB");
                end;
            'TS2B':
                begin
                    R."TS2B" := 'f1';
                    R.Validate("TS2B");
                end;
            'TS3B':
                begin
                    R."TS3B" := 'f1';
                    R.Validate("TS3B");
                end;
        end;
    end;

    local procedure FieldNoOf(F: Text): Integer
    var
        Tmp: Record "XRF Row";
    begin
        case F of
            'TR':
                exit(Tmp.FieldNo("TR"));
            'T2':
                exit(Tmp.FieldNo("T2"));
            'T3':
                exit(Tmp.FieldNo("T3"));
            'TSR':
                exit(Tmp.FieldNo("TSR"));
            'TS2':
                exit(Tmp.FieldNo("TS2"));
            'TS3':
                exit(Tmp.FieldNo("TS3"));
            'TRB':
                exit(Tmp.FieldNo("TRB"));
            'T2B':
                exit(Tmp.FieldNo("T2B"));
            'T3B':
                exit(Tmp.FieldNo("T3B"));
            'TSRB':
                exit(Tmp.FieldNo("TSRB"));
            'TS2B':
                exit(Tmp.FieldNo("TS2B"));
            'TS3B':
                exit(Tmp.FieldNo("TS3B"));
        end;
    end;

    local procedure ValidateFieldRef(var R: Record "XRF Row"; F: Text)
    var
        RR: RecordRef;
    begin
        RR.GetTable(R);
        RR.Field(FieldNoOf(F)).Validate('f1');
        RR.SetTable(R);
    end;

    local procedure ValidateTestPage(F: Text)
    var
        TP: TestPage "XRF Card";
    begin
        TP.OpenEdit();
        TP.GoToKey('A');
        case F of
            'TR':
                TP."TR".SetValue('f1');
            'T2':
                TP."T2".SetValue('f1');
            'T3':
                TP."T3".SetValue('f1');
            'TSR':
                TP."TSR".SetValue('f1');
            'TS2':
                TP."TS2".SetValue('f1');
            'TS3':
                TP."TS3".SetValue('f1');
        end;
        TP.Close();
    end;

    local procedure ValidateAction()
    var
        TP: TestPage "XRF Card";
    begin
        TP.OpenEdit();
        TP.GoToKey('A');
        TP.Go.Invoke();
        TP.Close();
    end;

    local procedure Cell(F: Text; State: Text; Want: Text)
    var
        R: Record "XRF Row";
        Found: Record "XRF Row";
        Other: Record "XRF Row";
        Child: Record "XRF Child";
        T: Record "XRF Row" temporary;
        T2: Record "XRF Row" temporary;
    begin
        H.Reset(F, FieldNoOf(F));
        case State of
            'insert':
                begin
                    H.Stored(R);
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'insert1':
                begin
                    H.Stored(R);
                    R.Name := 'mid';
                    ValidateOneArgument(R, F);
                end;
            'fref':
                begin
                    H.Stored(R);
                    R.Name := 'mid';
                    ValidateFieldRef(R, F);
                end;
            'ctrl':
                begin
                    H.Stored(R);
                    ValidateTestPage(F);
                end;
            'act':
                begin
                    H.Stored(R);
                    ValidateAction();
                end;
            'modsub':
                begin
                    H.Stored(R);
                    R.Name := 'mid';
                    H.ModifyValidates();
                    R.Modify(true);
                end;
            'modsub2':
                begin
                    H.Stored(R);
                    R.Name := 'm1';
                    R.Modify();
                    R.Name := 'mid';
                    H.ModifyValidates();
                    R.Modify(true);
                end;
            'get':
                begin
                    H.Stored(R);
                    Clear(R);
                    R.Get('A');
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'fresh':
                begin
                    H.Fresh(R);
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'temp':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
            'findfirst':
                begin
                    H.Stored(R);
                    Found.FindFirst();
                    Found.Name := 'mid';
                    ValidateTwoArguments(Found, F);
                end;
            'rename1':
                begin
                    H.Stored(R);
                    R.Rename('Z');
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'rename2':
                begin
                    H.Stored(R);
                    R.Rename('Z');
                    R.Rename('Y');
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'rename3':
                begin
                    H.Stored(R);
                    R.Rename('Z');
                    R.Rename('Y');
                    R.Rename('X');
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'rename_rel':
                begin
                    Child.DeleteAll();
                    H.Stored(R);
                    Child.Parent := 'A';
                    Child.Insert();
                    R.Rename('Z');
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'ins_modify':
                begin
                    H.Stored(R);
                    R.Name := 'm1';
                    R.Modify();
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'ins_modify2':
                begin
                    H.Stored(R);
                    R.Name := 'm1';
                    R.Modify();
                    R.Name := 'm2';
                    R.Modify();
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'ins_other_modify':
                begin
                    H.Stored(R);
                    Other.Get('A');
                    Other.Name := 'oth';
                    Other.Modify();
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'ins_other_delete':
                begin
                    H.Stored(R);
                    Other.Get('A');
                    Other.Delete();
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'ins_modfail':
                begin
                    H.Stored(R);
                    Other.Get('A');
                    Other.Delete();
                    R.Name := 'm1';
                    if R.Modify() then;
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'ins_renamefail':
                begin
                    H.Stored(R);
                    Other.Init();
                    Other."Code" := 'Z';
                    Other.Insert();
                    if R.Rename('Z') then;
                    R.Name := 'mid';
                    ValidateTwoArguments(R, F);
                end;
            'temp_rename1':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T.Rename('Z');
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
            'temp_rename2':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T.Rename('Z');
                    T.Rename('Y');
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
            'temp_rename3':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T.Rename('Z');
                    T.Rename('Y');
                    T.Rename('X');
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
            'temp_modify':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T.Name := 'm1';
                    T.Modify();
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
            'temp_modify2':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T.Name := 'm1';
                    T.Modify();
                    T.Name := 'm2';
                    T.Modify();
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
            'temp_modfail':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T2.Copy(T, true);
                    T2.Delete();
                    T.Name := 'm1';
                    if T.Modify() then;
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
            'temp_renamefail':
                begin
                    H.Fresh(T);
                    T.Insert();
                    T2.Copy(T, true);
                    T2.Init();
                    T2."Code" := 'Z';
                    T2.Insert();
                    if T.Rename('Z') then;
                    T.Name := 'mid';
                    ValidateTwoArguments(T, F);
                end;
        end;
        H.Expect(Want);
    end;

    [Test]
    procedure TR_insert()
    begin
        Cell('TR', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_insert1()
    begin
        Cell('TR', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_fref()
    begin
        Cell('TR', 'fref', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_ctrl()
    begin
        Cell('TR', 'ctrl', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TR_act()
    begin
        Cell('TR', 'act', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TR_modsub()
    begin
        Cell('TR', 'modsub', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_modsub2()
    begin
        Cell('TR', 'modsub2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_get()
    begin
        Cell('TR', 'get', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_fresh()
    begin
        Cell('TR', 'fresh', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TR_temp()
    begin
        Cell('TR', 'temp', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TR_findfirst()
    begin
        Cell('TR', 'findfirst', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_rename1()
    begin
        Cell('TR', 'rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TR_rename2()
    begin
        Cell('TR', 'rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TR_rename3()
    begin
        Cell('TR', 'rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TR_rename_rel()
    begin
        Cell('TR', 'rename_rel', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TR_ins_modify()
    begin
        Cell('TR', 'ins_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_ins_modify2()
    begin
        Cell('TR', 'ins_modify2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_ins_other_modify()
    begin
        Cell('TR', 'ins_other_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_ins_other_delete()
    begin
        Cell('TR', 'ins_other_delete', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_ins_modfail()
    begin
        Cell('TR', 'ins_modfail', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TR_temp_rename1()
    begin
        Cell('TR', 'temp_rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TR_temp_rename2()
    begin
        Cell('TR', 'temp_rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TR_temp_rename3()
    begin
        Cell('TR', 'temp_rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TR_temp_modify()
    begin
        Cell('TR', 'temp_modify', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TR_temp_modify2()
    begin
        Cell('TR', 'temp_modify2', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TR_temp_modfail()
    begin
        Cell('TR', 'temp_modfail', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T2_insert()
    begin
        Cell('T2', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_insert1()
    begin
        Cell('T2', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_fref()
    begin
        Cell('T2', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_ctrl()
    begin
        Cell('T2', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure T2_act()
    begin
        Cell('T2', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure T2_modsub()
    begin
        Cell('T2', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_modsub2()
    begin
        Cell('T2', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_get()
    begin
        Cell('T2', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_fresh()
    begin
        Cell('T2', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T2_temp()
    begin
        Cell('T2', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T2_findfirst()
    begin
        Cell('T2', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_rename1()
    begin
        Cell('T2', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure T2_rename2()
    begin
        Cell('T2', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure T2_rename3()
    begin
        Cell('T2', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure T2_rename_rel()
    begin
        Cell('T2', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure T2_ins_modify()
    begin
        Cell('T2', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_ins_modify2()
    begin
        Cell('T2', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_ins_other_modify()
    begin
        Cell('T2', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_ins_other_delete()
    begin
        Cell('T2', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_ins_modfail()
    begin
        Cell('T2', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2_temp_rename1()
    begin
        Cell('T2', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure T2_temp_rename2()
    begin
        Cell('T2', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure T2_temp_rename3()
    begin
        Cell('T2', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure T2_temp_modify()
    begin
        Cell('T2', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T2_temp_modify2()
    begin
        Cell('T2', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T2_temp_modfail()
    begin
        Cell('T2', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T3_insert()
    begin
        Cell('T3', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_insert1()
    begin
        Cell('T3', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_fref()
    begin
        Cell('T3', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_ctrl()
    begin
        Cell('T3', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure T3_act()
    begin
        Cell('T3', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure T3_modsub()
    begin
        Cell('T3', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_modsub2()
    begin
        Cell('T3', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_get()
    begin
        Cell('T3', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_fresh()
    begin
        Cell('T3', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T3_temp()
    begin
        Cell('T3', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T3_findfirst()
    begin
        Cell('T3', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_rename1()
    begin
        Cell('T3', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure T3_rename2()
    begin
        Cell('T3', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure T3_rename3()
    begin
        Cell('T3', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure T3_rename_rel()
    begin
        Cell('T3', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure T3_ins_modify()
    begin
        Cell('T3', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_ins_modify2()
    begin
        Cell('T3', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_ins_other_modify()
    begin
        Cell('T3', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_ins_other_delete()
    begin
        Cell('T3', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_ins_modfail()
    begin
        Cell('T3', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3_temp_rename1()
    begin
        Cell('T3', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure T3_temp_rename2()
    begin
        Cell('T3', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure T3_temp_rename3()
    begin
        Cell('T3', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure T3_temp_modify()
    begin
        Cell('T3', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T3_temp_modify2()
    begin
        Cell('T3', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure T3_temp_modfail()
    begin
        Cell('T3', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_insert()
    begin
        Cell('TSR', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_insert1()
    begin
        Cell('TSR', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_fref()
    begin
        Cell('TSR', 'fref', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_ctrl()
    begin
        Cell('TSR', 'ctrl', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TSR_act()
    begin
        Cell('TSR', 'act', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TSR_modsub()
    begin
        Cell('TSR', 'modsub', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_modsub2()
    begin
        Cell('TSR', 'modsub2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_get()
    begin
        Cell('TSR', 'get', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_fresh()
    begin
        Cell('TSR', 'fresh', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_temp()
    begin
        Cell('TSR', 'temp', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_findfirst()
    begin
        Cell('TSR', 'findfirst', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_rename1()
    begin
        Cell('TSR', 'rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_rename2()
    begin
        Cell('TSR', 'rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_rename3()
    begin
        Cell('TSR', 'rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_rename_rel()
    begin
        Cell('TSR', 'rename_rel', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_ins_modify()
    begin
        Cell('TSR', 'ins_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_ins_modify2()
    begin
        Cell('TSR', 'ins_modify2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_ins_other_modify()
    begin
        Cell('TSR', 'ins_other_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_ins_other_delete()
    begin
        Cell('TSR', 'ins_other_delete', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_ins_modfail()
    begin
        Cell('TSR', 'ins_modfail', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_temp_rename1()
    begin
        Cell('TSR', 'temp_rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_temp_rename2()
    begin
        Cell('TSR', 'temp_rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_temp_rename3()
    begin
        Cell('TSR', 'temp_rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_temp_modify()
    begin
        Cell('TSR', 'temp_modify', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_temp_modify2()
    begin
        Cell('TSR', 'temp_modify2', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TSR_temp_modfail()
    begin
        Cell('TSR', 'temp_modfail', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_insert()
    begin
        Cell('TS2', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_insert1()
    begin
        Cell('TS2', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_fref()
    begin
        Cell('TS2', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_ctrl()
    begin
        Cell('TS2', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TS2_act()
    begin
        Cell('TS2', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TS2_modsub()
    begin
        Cell('TS2', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_modsub2()
    begin
        Cell('TS2', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_get()
    begin
        Cell('TS2', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_fresh()
    begin
        Cell('TS2', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_temp()
    begin
        Cell('TS2', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_findfirst()
    begin
        Cell('TS2', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_rename1()
    begin
        Cell('TS2', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_rename2()
    begin
        Cell('TS2', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_rename3()
    begin
        Cell('TS2', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_rename_rel()
    begin
        Cell('TS2', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_ins_modify()
    begin
        Cell('TS2', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_ins_modify2()
    begin
        Cell('TS2', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_ins_other_modify()
    begin
        Cell('TS2', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_ins_other_delete()
    begin
        Cell('TS2', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_ins_modfail()
    begin
        Cell('TS2', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_temp_rename1()
    begin
        Cell('TS2', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_temp_rename2()
    begin
        Cell('TS2', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_temp_rename3()
    begin
        Cell('TS2', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_temp_modify()
    begin
        Cell('TS2', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_temp_modify2()
    begin
        Cell('TS2', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS2_temp_modfail()
    begin
        Cell('TS2', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_insert()
    begin
        Cell('TS3', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_insert1()
    begin
        Cell('TS3', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_fref()
    begin
        Cell('TS3', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_ctrl()
    begin
        Cell('TS3', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TS3_act()
    begin
        Cell('TS3', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure TS3_modsub()
    begin
        Cell('TS3', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_modsub2()
    begin
        Cell('TS3', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_get()
    begin
        Cell('TS3', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_fresh()
    begin
        Cell('TS3', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_temp()
    begin
        Cell('TS3', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_findfirst()
    begin
        Cell('TS3', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_rename1()
    begin
        Cell('TS3', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_rename2()
    begin
        Cell('TS3', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_rename3()
    begin
        Cell('TS3', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_rename_rel()
    begin
        Cell('TS3', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_ins_modify()
    begin
        Cell('TS3', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_ins_modify2()
    begin
        Cell('TS3', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_ins_other_modify()
    begin
        Cell('TS3', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_ins_other_delete()
    begin
        Cell('TS3', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_ins_modfail()
    begin
        Cell('TS3', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_temp_rename1()
    begin
        Cell('TS3', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_temp_rename2()
    begin
        Cell('TS3', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_temp_rename3()
    begin
        Cell('TS3', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_temp_modify()
    begin
        Cell('TS3', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_temp_modify2()
    begin
        Cell('TS3', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TS3_temp_modfail()
    begin
        Cell('TS3', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure TRB_insert()
    begin
        Cell('TRB', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TRB_insert1()
    begin
        Cell('TRB', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2B_insert()
    begin
        Cell('T2B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T2B_insert1()
    begin
        Cell('T2B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3B_insert()
    begin
        Cell('T3B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure T3B_insert1()
    begin
        Cell('T3B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSRB_insert()
    begin
        Cell('TSRB', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TSRB_insert1()
    begin
        Cell('TSRB', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2B_insert()
    begin
        Cell('TS2B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS2B_insert1()
    begin
        Cell('TS2B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3B_insert()
    begin
        Cell('TS3B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure TS3B_insert1()
    begin
        Cell('TS3B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;
}
