// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: none; own objects 85123..85141 (XRF Row and its table extension, XRF Child, XRF Log, the subscriber codeunits
//   XRF Subs *, XRF Modify Subs, XRF Card, XRF Help and the three XRF Tests * codeunits)
// local object: the field kinds, the subscriber forms and the callers of the Validate are what is under test.
// Cells of the field kind "Ext Plain": every subscriber form of the fixtures file, the callers and the record states below.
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
codeunit 85136 "XRF Tests Ext Plain"
{
    Subtype = Test;

    var
        H: Codeunit "XRF Help";

    local procedure ValidateTwoArguments(var R: Record "XRF Row"; F: Text)
    begin
        case F of
            'XR':
                R.Validate("XR", 'f1');
            'X2':
                R.Validate("X2", 'f1');
            'X3':
                R.Validate("X3", 'f1');
            'XSR':
                R.Validate("XSR", 'f1');
            'XS2':
                R.Validate("XS2", 'f1');
            'XS3':
                R.Validate("XS3", 'f1');
            'XRB':
                R.Validate("XRB", 'f1');
            'X2B':
                R.Validate("X2B", 'f1');
            'X3B':
                R.Validate("X3B", 'f1');
            'XSRB':
                R.Validate("XSRB", 'f1');
            'XS2B':
                R.Validate("XS2B", 'f1');
            'XS3B':
                R.Validate("XS3B", 'f1');
        end;
    end;

    local procedure ValidateOneArgument(var R: Record "XRF Row"; F: Text)
    begin
        case F of
            'XR':
                begin
                    R."XR" := 'f1';
                    R.Validate("XR");
                end;
            'X2':
                begin
                    R."X2" := 'f1';
                    R.Validate("X2");
                end;
            'X3':
                begin
                    R."X3" := 'f1';
                    R.Validate("X3");
                end;
            'XSR':
                begin
                    R."XSR" := 'f1';
                    R.Validate("XSR");
                end;
            'XS2':
                begin
                    R."XS2" := 'f1';
                    R.Validate("XS2");
                end;
            'XS3':
                begin
                    R."XS3" := 'f1';
                    R.Validate("XS3");
                end;
            'XRB':
                begin
                    R."XRB" := 'f1';
                    R.Validate("XRB");
                end;
            'X2B':
                begin
                    R."X2B" := 'f1';
                    R.Validate("X2B");
                end;
            'X3B':
                begin
                    R."X3B" := 'f1';
                    R.Validate("X3B");
                end;
            'XSRB':
                begin
                    R."XSRB" := 'f1';
                    R.Validate("XSRB");
                end;
            'XS2B':
                begin
                    R."XS2B" := 'f1';
                    R.Validate("XS2B");
                end;
            'XS3B':
                begin
                    R."XS3B" := 'f1';
                    R.Validate("XS3B");
                end;
        end;
    end;

    local procedure FieldNoOf(F: Text): Integer
    var
        Tmp: Record "XRF Row";
    begin
        case F of
            'XR':
                exit(Tmp.FieldNo("XR"));
            'X2':
                exit(Tmp.FieldNo("X2"));
            'X3':
                exit(Tmp.FieldNo("X3"));
            'XSR':
                exit(Tmp.FieldNo("XSR"));
            'XS2':
                exit(Tmp.FieldNo("XS2"));
            'XS3':
                exit(Tmp.FieldNo("XS3"));
            'XRB':
                exit(Tmp.FieldNo("XRB"));
            'X2B':
                exit(Tmp.FieldNo("X2B"));
            'X3B':
                exit(Tmp.FieldNo("X3B"));
            'XSRB':
                exit(Tmp.FieldNo("XSRB"));
            'XS2B':
                exit(Tmp.FieldNo("XS2B"));
            'XS3B':
                exit(Tmp.FieldNo("XS3B"));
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
            'XR':
                TP."XR".SetValue('f1');
            'X2':
                TP."X2".SetValue('f1');
            'X3':
                TP."X3".SetValue('f1');
            'XSR':
                TP."XSR".SetValue('f1');
            'XS2':
                TP."XS2".SetValue('f1');
            'XS3':
                TP."XS3".SetValue('f1');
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
    procedure XR_insert()
    begin
        Cell('XR', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_insert1()
    begin
        Cell('XR', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_fref()
    begin
        Cell('XR', 'fref', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_ctrl()
    begin
        Cell('XR', 'ctrl', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XR_act()
    begin
        Cell('XR', 'act', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XR_modsub()
    begin
        Cell('XR', 'modsub', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_modsub2()
    begin
        Cell('XR', 'modsub2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_get()
    begin
        Cell('XR', 'get', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_fresh()
    begin
        Cell('XR', 'fresh', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XR_temp()
    begin
        Cell('XR', 'temp', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XR_findfirst()
    begin
        Cell('XR', 'findfirst', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_rename1()
    begin
        Cell('XR', 'rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XR_rename2()
    begin
        Cell('XR', 'rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XR_rename3()
    begin
        Cell('XR', 'rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XR_rename_rel()
    begin
        Cell('XR', 'rename_rel', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XR_ins_modify()
    begin
        Cell('XR', 'ins_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_ins_modify2()
    begin
        Cell('XR', 'ins_modify2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_ins_other_modify()
    begin
        Cell('XR', 'ins_other_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_ins_other_delete()
    begin
        Cell('XR', 'ins_other_delete', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_ins_modfail()
    begin
        Cell('XR', 'ins_modfail', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XR_temp_rename1()
    begin
        Cell('XR', 'temp_rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XR_temp_rename2()
    begin
        Cell('XR', 'temp_rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XR_temp_rename3()
    begin
        Cell('XR', 'temp_rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XR_temp_modify()
    begin
        Cell('XR', 'temp_modify', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XR_temp_modify2()
    begin
        Cell('XR', 'temp_modify2', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XR_temp_modfail()
    begin
        Cell('XR', 'temp_modfail', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X2_insert()
    begin
        Cell('X2', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_insert1()
    begin
        Cell('X2', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_fref()
    begin
        Cell('X2', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_ctrl()
    begin
        Cell('X2', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure X2_act()
    begin
        Cell('X2', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure X2_modsub()
    begin
        Cell('X2', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_modsub2()
    begin
        Cell('X2', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_get()
    begin
        Cell('X2', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_fresh()
    begin
        Cell('X2', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X2_temp()
    begin
        Cell('X2', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X2_findfirst()
    begin
        Cell('X2', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_rename1()
    begin
        Cell('X2', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure X2_rename2()
    begin
        Cell('X2', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure X2_rename3()
    begin
        Cell('X2', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure X2_rename_rel()
    begin
        Cell('X2', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure X2_ins_modify()
    begin
        Cell('X2', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_ins_modify2()
    begin
        Cell('X2', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_ins_other_modify()
    begin
        Cell('X2', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_ins_other_delete()
    begin
        Cell('X2', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_ins_modfail()
    begin
        Cell('X2', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2_temp_rename1()
    begin
        Cell('X2', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure X2_temp_rename2()
    begin
        Cell('X2', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure X2_temp_rename3()
    begin
        Cell('X2', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure X2_temp_modify()
    begin
        Cell('X2', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X2_temp_modify2()
    begin
        Cell('X2', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X2_temp_modfail()
    begin
        Cell('X2', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X3_insert()
    begin
        Cell('X3', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_insert1()
    begin
        Cell('X3', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_fref()
    begin
        Cell('X3', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_ctrl()
    begin
        Cell('X3', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure X3_act()
    begin
        Cell('X3', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure X3_modsub()
    begin
        Cell('X3', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_modsub2()
    begin
        Cell('X3', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_get()
    begin
        Cell('X3', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_fresh()
    begin
        Cell('X3', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X3_temp()
    begin
        Cell('X3', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X3_findfirst()
    begin
        Cell('X3', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_rename1()
    begin
        Cell('X3', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure X3_rename2()
    begin
        Cell('X3', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure X3_rename3()
    begin
        Cell('X3', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure X3_rename_rel()
    begin
        Cell('X3', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure X3_ins_modify()
    begin
        Cell('X3', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_ins_modify2()
    begin
        Cell('X3', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_ins_other_modify()
    begin
        Cell('X3', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_ins_other_delete()
    begin
        Cell('X3', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_ins_modfail()
    begin
        Cell('X3', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3_temp_rename1()
    begin
        Cell('X3', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure X3_temp_rename2()
    begin
        Cell('X3', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure X3_temp_rename3()
    begin
        Cell('X3', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure X3_temp_modify()
    begin
        Cell('X3', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X3_temp_modify2()
    begin
        Cell('X3', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure X3_temp_modfail()
    begin
        Cell('X3', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_insert()
    begin
        Cell('XSR', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_insert1()
    begin
        Cell('XSR', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_fref()
    begin
        Cell('XSR', 'fref', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_ctrl()
    begin
        Cell('XSR', 'ctrl', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XSR_act()
    begin
        Cell('XSR', 'act', 'A r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XSR_modsub()
    begin
        Cell('XSR', 'modsub', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_modsub2()
    begin
        Cell('XSR', 'modsub2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_get()
    begin
        Cell('XSR', 'get', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_fresh()
    begin
        Cell('XSR', 'fresh', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_temp()
    begin
        Cell('XSR', 'temp', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_findfirst()
    begin
        Cell('XSR', 'findfirst', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_rename1()
    begin
        Cell('XSR', 'rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_rename2()
    begin
        Cell('XSR', 'rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_rename3()
    begin
        Cell('XSR', 'rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_rename_rel()
    begin
        Cell('XSR', 'rename_rel', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_ins_modify()
    begin
        Cell('XSR', 'ins_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_ins_modify2()
    begin
        Cell('XSR', 'ins_modify2', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_ins_other_modify()
    begin
        Cell('XSR', 'ins_other_modify', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_ins_other_delete()
    begin
        Cell('XSR', 'ins_other_delete', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_ins_modfail()
    begin
        Cell('XSR', 'ins_modfail', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_temp_rename1()
    begin
        Cell('XSR', 'temp_rename1', 'A r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_temp_rename2()
    begin
        Cell('XSR', 'temp_rename2', 'A r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_temp_rename3()
    begin
        Cell('XSR', 'temp_rename3', 'A r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_temp_modify()
    begin
        Cell('XSR', 'temp_modify', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_temp_modify2()
    begin
        Cell('XSR', 'temp_modify2', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XSR_temp_modfail()
    begin
        Cell('XSR', 'temp_modfail', 'A r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_insert()
    begin
        Cell('XS2', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_insert1()
    begin
        Cell('XS2', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_fref()
    begin
        Cell('XS2', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_ctrl()
    begin
        Cell('XS2', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XS2_act()
    begin
        Cell('XS2', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XS2_modsub()
    begin
        Cell('XS2', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_modsub2()
    begin
        Cell('XS2', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_get()
    begin
        Cell('XS2', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_fresh()
    begin
        Cell('XS2', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_temp()
    begin
        Cell('XS2', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_findfirst()
    begin
        Cell('XS2', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_rename1()
    begin
        Cell('XS2', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_rename2()
    begin
        Cell('XS2', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_rename3()
    begin
        Cell('XS2', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_rename_rel()
    begin
        Cell('XS2', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_ins_modify()
    begin
        Cell('XS2', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_ins_modify2()
    begin
        Cell('XS2', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_ins_other_modify()
    begin
        Cell('XS2', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_ins_other_delete()
    begin
        Cell('XS2', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_ins_modfail()
    begin
        Cell('XS2', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_temp_rename1()
    begin
        Cell('XS2', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_temp_rename2()
    begin
        Cell('XS2', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_temp_rename3()
    begin
        Cell('XS2', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_temp_modify()
    begin
        Cell('XS2', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_temp_modify2()
    begin
        Cell('XS2', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS2_temp_modfail()
    begin
        Cell('XS2', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_insert()
    begin
        Cell('XS3', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_insert1()
    begin
        Cell('XS3', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_fref()
    begin
        Cell('XS3', 'fref', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_ctrl()
    begin
        Cell('XS3', 'ctrl', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XS3_act()
    begin
        Cell('XS3', 'act', 'A x=A:V0/n0/F0 r=A:V0/n0/F1;X x=A:V0/n0/F0 r=A:V0/n0/F1;E x=A:V0/n0/F0 r=A:V0/n0/F1;');
    end;

    [Test]
    procedure XS3_modsub()
    begin
        Cell('XS3', 'modsub', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_modsub2()
    begin
        Cell('XS3', 'modsub2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_get()
    begin
        Cell('XS3', 'get', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_fresh()
    begin
        Cell('XS3', 'fresh', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_temp()
    begin
        Cell('XS3', 'temp', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_findfirst()
    begin
        Cell('XS3', 'findfirst', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_rename1()
    begin
        Cell('XS3', 'rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_rename2()
    begin
        Cell('XS3', 'rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_rename3()
    begin
        Cell('XS3', 'rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_rename_rel()
    begin
        Cell('XS3', 'rename_rel', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_ins_modify()
    begin
        Cell('XS3', 'ins_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_ins_modify2()
    begin
        Cell('XS3', 'ins_modify2', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_ins_other_modify()
    begin
        Cell('XS3', 'ins_other_modify', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_ins_other_delete()
    begin
        Cell('XS3', 'ins_other_delete', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_ins_modfail()
    begin
        Cell('XS3', 'ins_modfail', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_temp_rename1()
    begin
        Cell('XS3', 'temp_rename1', 'A x=Z:V0/mid/F0 r=Z:V0/mid/F1;X x=Z:V0/mid/F0 r=Z:V0/mid/F1;E x=Z:V0/mid/F0 r=Z:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_temp_rename2()
    begin
        Cell('XS3', 'temp_rename2', 'A x=Y:V0/mid/F0 r=Y:V0/mid/F1;X x=Y:V0/mid/F0 r=Y:V0/mid/F1;E x=Y:V0/mid/F0 r=Y:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_temp_rename3()
    begin
        Cell('XS3', 'temp_rename3', 'A x=X:V0/mid/F0 r=X:V0/mid/F1;X x=X:V0/mid/F0 r=X:V0/mid/F1;E x=X:V0/mid/F0 r=X:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_temp_modify()
    begin
        Cell('XS3', 'temp_modify', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_temp_modify2()
    begin
        Cell('XS3', 'temp_modify2', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XS3_temp_modfail()
    begin
        Cell('XS3', 'temp_modfail', 'A x=B:V0/mid/F0 r=B:V0/mid/F1;X x=B:V0/mid/F0 r=B:V0/mid/F1;E x=B:V0/mid/F0 r=B:V0/mid/F1;');
    end;

    [Test]
    procedure XRB_insert()
    begin
        Cell('XRB', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XRB_insert1()
    begin
        Cell('XRB', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2B_insert()
    begin
        Cell('X2B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X2B_insert1()
    begin
        Cell('X2B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3B_insert()
    begin
        Cell('X3B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure X3B_insert1()
    begin
        Cell('X3B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSRB_insert()
    begin
        Cell('XSRB', 'insert', 'A r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XSRB_insert1()
    begin
        Cell('XSRB', 'insert1', 'A r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2B_insert()
    begin
        Cell('XS2B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS2B_insert1()
    begin
        Cell('XS2B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3B_insert()
    begin
        Cell('XS3B', 'insert', 'A x=A:V0/mid/F0 r=A:V0/mid/F1;X x=A:V0/mid/F0 r=A:V0/mid/F1;E x=A:V0/mid/F0 r=A:V0/mid/F1;');
    end;

    [Test]
    procedure XS3B_insert1()
    begin
        Cell('XS3B', 'insert1', 'A x=A:V0/mid/F1 r=A:V0/mid/F1;X x=A:V0/mid/F1 r=A:V0/mid/F1;E x=A:V0/mid/F1 r=A:V0/mid/F1;');
    end;
}
