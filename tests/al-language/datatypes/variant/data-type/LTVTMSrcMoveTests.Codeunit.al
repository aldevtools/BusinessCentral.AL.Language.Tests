// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: LTVTMSrcObjects.al (table 96980), LTVTMSrcImpl.al (interface "LT VTM Src Source", codeunit 96990)
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts (al-runner issue 12399): a by-value Variant parameter that took a record result (of a procedure, of an interface
//   method, of a ternary of two results) shares its table with everything the value moves on to: `W := V`, a by-value
//   parameter, the returned value, an array element and CopyArray. The source record is not touched.
// Every test's callee writes row 2 into its parameter V first (the "Untouched" tests do not), then moves V to a holder W.
//   "a,b,c g=n": a = rows W shows at the move; b = rows V shows after row 3 is written through W; c = rows W shows after
//   row 4 is written through V; n = rows the source record holds at the end. The return takers answer "a,b g=n": a = rows
//   the returned value shows, b = after a row is written through it. The direct ones answer "a g=n".
// Not measured: an interface method or event as the callee, a table or page method result, a ternary of a result and a
//   variable.
// BC versions: 27 - 29

codeunit 96994 "LT VTM Src Move Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        GA: Record "LT VTM Src Row" temporary;
        GB: Record "LT VTM Src Row" temporary;
        Impl: Codeunit "LT VTM Src Impl";
        Out: Text;

    local procedure N(var V: Variant): Integer
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        exit(R.Count());
    end;

    local procedure Ins(var V: Variant; Id: Integer)
    var
        R: RecordRef;
        F: FieldRef;
    begin
        R.GetTable(V);
        F := R.Field(1);
        F.Value := Id;
        R.Insert();
    end;

    local procedure Vec(var V: Variant; var W: Variant)
    var
        a: Integer;
        b: Integer;
    begin
        a := N(W);
        Ins(W, 3);
        b := N(V);
        Ins(V, 4);
        Out := StrSubstNo('%1,%2,%3', a, b, N(W));
    end;

    local procedure TakeAssign(V: Variant)
    var
        W: Variant;
    begin
        Ins(V, 2);
        W := V;
        Vec(V, W);
    end;

    // Moved before anything is written to V: a shared table gives 0,1,2, a new empty one 0,0,1.
    local procedure TakeAssignUntouched(V: Variant)
    var
        W: Variant;
    begin
        W := V;
        Vec(V, W);
    end;

    local procedure Inner(W: Variant)
    var
        a: Integer;
    begin
        a := N(W);
        Ins(W, 3);
        Out := Format(a);
    end;

    local procedure TakeByValue(V: Variant)
    var
        b: Integer;
        c: Integer;
    begin
        Ins(V, 2);
        Inner(V);
        b := N(V);
        Ins(V, 4);
        c := N(V);
        Out := StrSubstNo('%1,%2,%3', Out, b, c);
    end;

    local procedure TakeElement(V: Variant)
    var
        A: array[2] of Variant;
    begin
        Ins(V, 2);
        A[1] := V;
        Vec(V, A[1]);
    end;

    local procedure TakeCopyArray(V: Variant)
    var
        A: array[2] of Variant;
        B: array[2] of Variant;
    begin
        Ins(V, 2);
        A[1] := V;
        CopyArray(B, A, 1);
        Vec(V, B[1]);
    end;

    // The copy against the array element it was copied from.
    local procedure TakeCopyArrayVsElement(V: Variant)
    var
        A: array[2] of Variant;
        B: array[2] of Variant;
    begin
        Ins(V, 2);
        A[1] := V;
        CopyArray(B, A, 1);
        Vec(A[1], B[1]);
    end;

    local procedure Same(V: Variant): Variant
    begin
        Ins(V, 2);
        exit(V);
    end;

    local procedure Returned(W: Variant)
    var
        a: Integer;
    begin
        a := N(W);
        Ins(W, 3);
        Out := StrSubstNo('%1,%2', a, N(W));
    end;

    local procedure Direct(T: RecordRef)
    var
        a: Integer;
    begin
        a := T.Count();
        Out := Format(a);
    end;

    local procedure Fill(Filled: Boolean)
    begin
        GA.DeleteAll();
        GB.DeleteAll();
        Impl.Reset();
        if Filled then begin
            GA.Id := 1;
            GA.Insert();
            GB.Id := 1;
            GB.Insert();
            Impl.Put(1);
        end;
        Out := '';
    end;

    local procedure FA(): Record "LT VTM Src Row" temporary
    begin
        exit(GA);
    end;

    local procedure FB(): Record "LT VTM Src Row" temporary
    begin
        exit(GB);
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, StrSubstNo('%1 g=%2', Out, GA.Count()), 'holders and source rows');
    end;

    local procedure CheckIface(Expected: Text)
    begin
        Assert.AreEqual(Expected, StrSubstNo('%1 g=%2', Out, Impl.Cnt()), 'holders and source rows');
    end;

    // ---- W := V ----

    [Test]
    procedure Proc_Assign_Empty()
    begin
        Fill(false);
        TakeAssign(FA());
        Check('1,2,3 g=0');
    end;

    [Test]
    procedure Proc_Assign_Filled()
    begin
        Fill(true);
        TakeAssign(FA());
        Check('1,2,3 g=1');
    end;

    [Test]
    procedure Iface_Assign_Empty()
    var
        Src: Interface "LT VTM Src Source";
    begin
        Fill(false);
        Src := Impl;
        TakeAssign(Src.Buffer());
        CheckIface('1,2,3 g=0');
    end;

    [Test]
    procedure Iface_Assign_Filled()
    var
        Src: Interface "LT VTM Src Source";
    begin
        Fill(true);
        Src := Impl;
        TakeAssign(Src.Buffer());
        CheckIface('1,2,3 g=1');
    end;

    [Test]
    procedure Tern_Assign_Empty()
    var
        Pick: Boolean;
    begin
        Fill(false);
        Pick := true;
        TakeAssign(Pick ? FA() : FB());
        Check('1,2,3 g=0');
    end;

    [Test]
    procedure Tern_Assign_Filled()
    var
        Pick: Boolean;
    begin
        Fill(true);
        Pick := true;
        TakeAssign(Pick ? FA() : FB());
        Check('1,2,3 g=1');
    end;

    [Test]
    procedure Proc_Untouched_Filled()
    begin
        Fill(true);
        TakeAssignUntouched(FA());
        Check('0,1,2 g=1');
    end;

    [Test]
    procedure Iface_Untouched_Filled()
    var
        Src: Interface "LT VTM Src Source";
    begin
        Fill(true);
        Src := Impl;
        TakeAssignUntouched(Src.Buffer());
        CheckIface('0,1,2 g=1');
    end;

    [Test]
    procedure Tern_Untouched_Filled()
    var
        Pick: Boolean;
    begin
        Fill(true);
        Pick := true;
        TakeAssignUntouched(Pick ? FA() : FB());
        Check('0,1,2 g=1');
    end;

    // ---- By value again ----

    [Test]
    procedure Proc_ByValue_Empty()
    begin
        Fill(false);
        TakeByValue(FA());
        Check('1,2,3 g=0');
    end;

    [Test]
    procedure Proc_ByValue_Filled()
    begin
        Fill(true);
        TakeByValue(FA());
        Check('1,2,3 g=1');
    end;

    [Test]
    procedure Iface_ByValue_Empty()
    var
        Src: Interface "LT VTM Src Source";
    begin
        Fill(false);
        Src := Impl;
        TakeByValue(Src.Buffer());
        CheckIface('1,2,3 g=0');
    end;

    [Test]
    procedure Iface_ByValue_Filled()
    var
        Src: Interface "LT VTM Src Source";
    begin
        Fill(true);
        Src := Impl;
        TakeByValue(Src.Buffer());
        CheckIface('1,2,3 g=1');
    end;

    [Test]
    procedure Tern_ByValue_Empty()
    var
        Pick: Boolean;
    begin
        Fill(false);
        Pick := true;
        TakeByValue(Pick ? FA() : FB());
        Check('1,2,3 g=0');
    end;

    [Test]
    procedure Tern_ByValue_Filled()
    var
        Pick: Boolean;
    begin
        Fill(true);
        Pick := true;
        TakeByValue(Pick ? FA() : FB());
        Check('1,2,3 g=1');
    end;

    // ---- Returned, then assigned ----

    [Test]
    procedure Proc_Return_Empty()
    var
        W: Variant;
    begin
        Fill(false);
        W := Same(FA());
        Returned(W);
        Check('1,2 g=0');
    end;

    [Test]
    procedure Proc_Return_Filled()
    var
        W: Variant;
    begin
        Fill(true);
        W := Same(FA());
        Returned(W);
        Check('1,2 g=1');
    end;

    [Test]
    procedure Iface_Return_Filled()
    var
        Src: Interface "LT VTM Src Source";
        W: Variant;
    begin
        Fill(true);
        Src := Impl;
        W := Same(Src.Buffer());
        Returned(W);
        CheckIface('1,2 g=1');
    end;

    [Test]
    procedure Tern_Return_Filled()
    var
        Pick: Boolean;
        W: Variant;
    begin
        Fill(true);
        Pick := true;
        W := Same(Pick ? FA() : FB());
        Returned(W);
        Check('1,2 g=1');
    end;

    // ---- Returned, used directly ----

    [Test]
    procedure Proc_ReturnDirect_Filled()
    var
        R: RecordRef;
    begin
        Fill(true);
        R.GetTable(Same(FA()));
        Direct(R);
        Check('1 g=1');
    end;

    [Test]
    procedure Iface_ReturnDirect_Filled()
    var
        Src: Interface "LT VTM Src Source";
        R: RecordRef;
    begin
        Fill(true);
        Src := Impl;
        R.GetTable(Same(Src.Buffer()));
        Direct(R);
        CheckIface('1 g=1');
    end;

    [Test]
    procedure Tern_ReturnDirect_Filled()
    var
        Pick: Boolean;
        R: RecordRef;
    begin
        Fill(true);
        Pick := true;
        R.GetTable(Same(Pick ? FA() : FB()));
        Direct(R);
        Check('1 g=1');
    end;

    // ---- Array element, CopyArray ----

    [Test]
    procedure Proc_Element_Filled()
    begin
        Fill(true);
        TakeElement(FA());
        Check('1,2,3 g=1');
    end;

    [Test]
    procedure Proc_CopyArray_Empty()
    begin
        Fill(false);
        TakeCopyArray(FA());
        Check('1,2,3 g=0');
    end;

    [Test]
    procedure Proc_CopyArray_Filled()
    begin
        Fill(true);
        TakeCopyArray(FA());
        Check('1,2,3 g=1');
    end;

    [Test]
    procedure Iface_CopyArray_Empty()
    var
        Src: Interface "LT VTM Src Source";
    begin
        Fill(false);
        Src := Impl;
        TakeCopyArray(Src.Buffer());
        CheckIface('1,2,3 g=0');
    end;

    [Test]
    procedure Iface_CopyArray_Filled()
    var
        Src: Interface "LT VTM Src Source";
    begin
        Fill(true);
        Src := Impl;
        TakeCopyArray(Src.Buffer());
        CheckIface('1,2,3 g=1');
    end;

    [Test]
    procedure Tern_CopyArray_Empty()
    var
        Pick: Boolean;
    begin
        Fill(false);
        Pick := true;
        TakeCopyArray(Pick ? FA() : FB());
        Check('1,2,3 g=0');
    end;

    [Test]
    procedure Tern_CopyArray_Filled()
    var
        Pick: Boolean;
    begin
        Fill(true);
        Pick := true;
        TakeCopyArray(Pick ? FA() : FB());
        Check('1,2,3 g=1');
    end;

    [Test]
    procedure Proc_CopyArrayVsElement_Filled()
    begin
        Fill(true);
        TakeCopyArrayVsElement(FA());
        Check('1,2,3 g=1');
    end;
}
