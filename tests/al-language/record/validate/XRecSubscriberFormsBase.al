// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: none; own objects 85123..85141 (XRF Row and its table extension, XRF Child, XRF Log, the subscriber codeunits
//   XRF Subs *, XRF Modify Subs, XRF Card, XRF Help and the three XRF Tests * codeunits)
// local object: the field kinds, the subscriber forms and the callers of the Validate are what is under test.
// Cells of the field kind "Base": every subscriber form of the fixtures file, the callers and the record states below.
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
codeunit 85138 "XRF Tests Base"
{
    Subtype = Test;

    var
        H: Codeunit "XRF Help";

    local procedure ValidateTwoArguments(var R: Record "XRF Row"; F: Text)
    begin
        case F of
            'BR':
                R.Validate("BR", 'f1');
            'B2':
                R.Validate("B2", 'f1');
            'B3':
                R.Validate("B3", 'f1');
            'BSR':
                R.Validate("BSR", 'f1');
            'BS2':
                R.Validate("BS2", 'f1');
            'BS3':
                R.Validate("BS3", 'f1');
            'BRB':
                R.Validate("BRB", 'f1');
            'B2B':
                R.Validate("B2B", 'f1');
            'B3B':
                R.Validate("B3B", 'f1');
            'BSRB':
                R.Validate("BSRB", 'f1');
            'BS2B':
                R.Validate("BS2B", 'f1');
            'BS3B':
                R.Validate("BS3B", 'f1');
        end;
    end;

    local procedure ValidateOneArgument(var R: Record "XRF Row"; F: Text)
    begin
        case F of
            'BR':
                begin
                    R."BR" := 'f1';
                    R.Validate("BR");
                end;
            'B2':
                begin
                    R."B2" := 'f1';
                    R.Validate("B2");
                end;
            'B3':
                begin
                    R."B3" := 'f1';
                    R.Validate("B3");
                end;
            'BSR':
                begin
                    R."BSR" := 'f1';
                    R.Validate("BSR");
                end;
            'BS2':
                begin
                    R."BS2" := 'f1';
                    R.Validate("BS2");
                end;
            'BS3':
                begin
                    R."BS3" := 'f1';
                    R.Validate("BS3");
                end;
            'BRB':
                begin
                    R."BRB" := 'f1';
                    R.Validate("BRB");
                end;
            'B2B':
                begin
                    R."B2B" := 'f1';
                    R.Validate("B2B");
                end;
            'B3B':
                begin
                    R."B3B" := 'f1';
                    R.Validate("B3B");
                end;
            'BSRB':
                begin
                    R."BSRB" := 'f1';
                    R.Validate("BSRB");
                end;
            'BS2B':
                begin
                    R."BS2B" := 'f1';
                    R.Validate("BS2B");
                end;
            'BS3B':
                begin
                    R."BS3B" := 'f1';
                    R.Validate("BS3B");
                end;
        end;
    end;

    local procedure FieldNoOf(F: Text): Integer
    var
        Tmp: Record "XRF Row";
    begin
        case F of
            'BR':
                exit(Tmp.FieldNo("BR"));
            'B2':
                exit(Tmp.FieldNo("B2"));
            'B3':
                exit(Tmp.FieldNo("B3"));
            'BSR':
                exit(Tmp.FieldNo("BSR"));
            'BS2':
                exit(Tmp.FieldNo("BS2"));
            'BS3':
                exit(Tmp.FieldNo("BS3"));
            'BRB':
                exit(Tmp.FieldNo("BRB"));
            'B2B':
                exit(Tmp.FieldNo("B2B"));
            'B3B':
                exit(Tmp.FieldNo("B3B"));
            'BSRB':
                exit(Tmp.FieldNo("BSRB"));
            'BS2B':
                exit(Tmp.FieldNo("BS2B"));
            'BS3B':
                exit(Tmp.FieldNo("BS3B"));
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
            'BR':
                TP."BR".SetValue('f1');
            'B2':
                TP."B2".SetValue('f1');
            'B3':
                TP."B3".SetValue('f1');
            'BSR':
                TP."BSR".SetValue('f1');
            'BS2':
                TP."BS2".SetValue('f1');
            'BS3':
                TP."BS3".SetValue('f1');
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
    procedure BR_insert()
    begin
        Cell('BR', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_insert1()
    begin
        Cell('BR', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_fref()
    begin
        Cell('BR', 'fref', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_ctrl()
    begin
        Cell('BR', 'ctrl', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BR_act()
    begin
        Cell('BR', 'act', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BR_modsub()
    begin
        Cell('BR', 'modsub', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_modsub2()
    begin
        Cell('BR', 'modsub2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_get()
    begin
        Cell('BR', 'get', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_fresh()
    begin
        Cell('BR', 'fresh', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BR_temp()
    begin
        Cell('BR', 'temp', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BR_findfirst()
    begin
        Cell('BR', 'findfirst', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_rename1()
    begin
        Cell('BR', 'rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BR_rename2()
    begin
        Cell('BR', 'rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BR_rename3()
    begin
        Cell('BR', 'rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BR_rename_rel()
    begin
        Cell('BR', 'rename_rel', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BR_ins_modify()
    begin
        Cell('BR', 'ins_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_ins_modify2()
    begin
        Cell('BR', 'ins_modify2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_ins_other_modify()
    begin
        Cell('BR', 'ins_other_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_ins_other_delete()
    begin
        Cell('BR', 'ins_other_delete', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_ins_modfail()
    begin
        Cell('BR', 'ins_modfail', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BR_temp_rename1()
    begin
        Cell('BR', 'temp_rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BR_temp_rename2()
    begin
        Cell('BR', 'temp_rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BR_temp_rename3()
    begin
        Cell('BR', 'temp_rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BR_temp_modify()
    begin
        Cell('BR', 'temp_modify', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BR_temp_modify2()
    begin
        Cell('BR', 'temp_modify2', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BR_temp_modfail()
    begin
        Cell('BR', 'temp_modfail', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B2_insert()
    begin
        Cell('B2', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_insert1()
    begin
        Cell('B2', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_fref()
    begin
        Cell('B2', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_ctrl()
    begin
        Cell('B2', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure B2_act()
    begin
        Cell('B2', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure B2_modsub()
    begin
        Cell('B2', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_modsub2()
    begin
        Cell('B2', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_get()
    begin
        Cell('B2', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_fresh()
    begin
        Cell('B2', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B2_temp()
    begin
        Cell('B2', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B2_findfirst()
    begin
        Cell('B2', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_rename1()
    begin
        Cell('B2', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure B2_rename2()
    begin
        Cell('B2', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure B2_rename3()
    begin
        Cell('B2', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure B2_rename_rel()
    begin
        Cell('B2', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure B2_ins_modify()
    begin
        Cell('B2', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_ins_modify2()
    begin
        Cell('B2', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_ins_other_modify()
    begin
        Cell('B2', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_ins_other_delete()
    begin
        Cell('B2', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_ins_modfail()
    begin
        Cell('B2', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2_temp_rename1()
    begin
        Cell('B2', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure B2_temp_rename2()
    begin
        Cell('B2', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure B2_temp_rename3()
    begin
        Cell('B2', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure B2_temp_modify()
    begin
        Cell('B2', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B2_temp_modify2()
    begin
        Cell('B2', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B2_temp_modfail()
    begin
        Cell('B2', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B3_insert()
    begin
        Cell('B3', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_insert1()
    begin
        Cell('B3', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_fref()
    begin
        Cell('B3', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_ctrl()
    begin
        Cell('B3', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure B3_act()
    begin
        Cell('B3', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure B3_modsub()
    begin
        Cell('B3', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_modsub2()
    begin
        Cell('B3', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_get()
    begin
        Cell('B3', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_fresh()
    begin
        Cell('B3', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B3_temp()
    begin
        Cell('B3', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B3_findfirst()
    begin
        Cell('B3', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_rename1()
    begin
        Cell('B3', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure B3_rename2()
    begin
        Cell('B3', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure B3_rename3()
    begin
        Cell('B3', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure B3_rename_rel()
    begin
        Cell('B3', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure B3_ins_modify()
    begin
        Cell('B3', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_ins_modify2()
    begin
        Cell('B3', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_ins_other_modify()
    begin
        Cell('B3', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_ins_other_delete()
    begin
        Cell('B3', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_ins_modfail()
    begin
        Cell('B3', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3_temp_rename1()
    begin
        Cell('B3', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure B3_temp_rename2()
    begin
        Cell('B3', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure B3_temp_rename3()
    begin
        Cell('B3', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure B3_temp_modify()
    begin
        Cell('B3', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B3_temp_modify2()
    begin
        Cell('B3', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure B3_temp_modfail()
    begin
        Cell('B3', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_insert()
    begin
        Cell('BSR', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_insert1()
    begin
        Cell('BSR', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_fref()
    begin
        Cell('BSR', 'fref', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_ctrl()
    begin
        Cell('BSR', 'ctrl', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BSR_act()
    begin
        Cell('BSR', 'act', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BSR_modsub()
    begin
        Cell('BSR', 'modsub', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_modsub2()
    begin
        Cell('BSR', 'modsub2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_get()
    begin
        Cell('BSR', 'get', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_fresh()
    begin
        Cell('BSR', 'fresh', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_temp()
    begin
        Cell('BSR', 'temp', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_findfirst()
    begin
        Cell('BSR', 'findfirst', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_rename1()
    begin
        Cell('BSR', 'rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_rename2()
    begin
        Cell('BSR', 'rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_rename3()
    begin
        Cell('BSR', 'rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_rename_rel()
    begin
        Cell('BSR', 'rename_rel', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_ins_modify()
    begin
        Cell('BSR', 'ins_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_ins_modify2()
    begin
        Cell('BSR', 'ins_modify2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_ins_other_modify()
    begin
        Cell('BSR', 'ins_other_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_ins_other_delete()
    begin
        Cell('BSR', 'ins_other_delete', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_ins_modfail()
    begin
        Cell('BSR', 'ins_modfail', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_temp_rename1()
    begin
        Cell('BSR', 'temp_rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_temp_rename2()
    begin
        Cell('BSR', 'temp_rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_temp_rename3()
    begin
        Cell('BSR', 'temp_rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_temp_modify()
    begin
        Cell('BSR', 'temp_modify', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_temp_modify2()
    begin
        Cell('BSR', 'temp_modify2', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BSR_temp_modfail()
    begin
        Cell('BSR', 'temp_modfail', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_insert()
    begin
        Cell('BS2', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_insert1()
    begin
        Cell('BS2', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_fref()
    begin
        Cell('BS2', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_ctrl()
    begin
        Cell('BS2', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BS2_act()
    begin
        Cell('BS2', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BS2_modsub()
    begin
        Cell('BS2', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_modsub2()
    begin
        Cell('BS2', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_get()
    begin
        Cell('BS2', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_fresh()
    begin
        Cell('BS2', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_temp()
    begin
        Cell('BS2', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_findfirst()
    begin
        Cell('BS2', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_rename1()
    begin
        Cell('BS2', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_rename2()
    begin
        Cell('BS2', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_rename3()
    begin
        Cell('BS2', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_rename_rel()
    begin
        Cell('BS2', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_ins_modify()
    begin
        Cell('BS2', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_ins_modify2()
    begin
        Cell('BS2', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_ins_other_modify()
    begin
        Cell('BS2', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_ins_other_delete()
    begin
        Cell('BS2', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_ins_modfail()
    begin
        Cell('BS2', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_temp_rename1()
    begin
        Cell('BS2', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_temp_rename2()
    begin
        Cell('BS2', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_temp_rename3()
    begin
        Cell('BS2', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_temp_modify()
    begin
        Cell('BS2', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_temp_modify2()
    begin
        Cell('BS2', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS2_temp_modfail()
    begin
        Cell('BS2', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_insert()
    begin
        Cell('BS3', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_insert1()
    begin
        Cell('BS3', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_fref()
    begin
        Cell('BS3', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_ctrl()
    begin
        Cell('BS3', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BS3_act()
    begin
        Cell('BS3', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure BS3_modsub()
    begin
        Cell('BS3', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_modsub2()
    begin
        Cell('BS3', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_get()
    begin
        Cell('BS3', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_fresh()
    begin
        Cell('BS3', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_temp()
    begin
        Cell('BS3', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_findfirst()
    begin
        Cell('BS3', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_rename1()
    begin
        Cell('BS3', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_rename2()
    begin
        Cell('BS3', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_rename3()
    begin
        Cell('BS3', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_rename_rel()
    begin
        Cell('BS3', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_ins_modify()
    begin
        Cell('BS3', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_ins_modify2()
    begin
        Cell('BS3', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_ins_other_modify()
    begin
        Cell('BS3', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_ins_other_delete()
    begin
        Cell('BS3', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_ins_modfail()
    begin
        Cell('BS3', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_temp_rename1()
    begin
        Cell('BS3', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_temp_rename2()
    begin
        Cell('BS3', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_temp_rename3()
    begin
        Cell('BS3', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_temp_modify()
    begin
        Cell('BS3', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_temp_modify2()
    begin
        Cell('BS3', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BS3_temp_modfail()
    begin
        Cell('BS3', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure BRB_insert()
    begin
        Cell('BRB', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BRB_insert1()
    begin
        Cell('BRB', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2B_insert()
    begin
        Cell('B2B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B2B_insert1()
    begin
        Cell('B2B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3B_insert()
    begin
        Cell('B3B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure B3B_insert1()
    begin
        Cell('B3B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSRB_insert()
    begin
        Cell('BSRB', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BSRB_insert1()
    begin
        Cell('BSRB', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2B_insert()
    begin
        Cell('BS2B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS2B_insert1()
    begin
        Cell('BS2B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3B_insert()
    begin
        Cell('BS3B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure BS3B_insert1()
    begin
        Cell('BS3B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;
}
