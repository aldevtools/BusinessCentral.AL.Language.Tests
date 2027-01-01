// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LTVTMObjects.al (tables 96950-96952, codeunits 96950-96955, page and report 96950)
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts (al-runner issue 12399): a Variant assigned from another Variant, or from a Variant result, that holds a temporary
//   record gets the same temporary table. A row inserted through either side shows through the other, rows deleted through
//   one side are gone for the other, and the rows stay when the source is cleared, reassigned or out of scope. Same for
//   every source form, target form and holder below. A Variant assigned from a temporary record VARIABLE behaves
//   differently (codeunit 96111). Codeunit 96471 "LT VFV Tests" has the first cells; record state, TableType = Temporary
//   and events are in codeunit 96957, arrays in codeunit 96110.
// Not measured: a target Variant in a table global or an XmlPort, query or enum holder; position apart from the other
//   state; BC 27.5 and 29.0 before the CI run.
// BC versions: 27 - 29

codeunit 96956 "LT VTM Move Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT VTM Holder";
        S: Codeunit "LT VTM Single";
        B: Codeunit "LT VTM Builder";
        O: Codeunit "LT VTM Obs";
        G: Variant;
        G2: Variant;

    local procedure StdView(): Text
    begin
        exit('VERSION(1) SORTING(Field1) WHERE(Field1=1(1..99))');
    end;

    // What one side sees right after the move: 3 rows, temporary, position 2, the filter.
    local procedure Std(): Text
    begin
        exit('n=3 t=Yes pos=2 view=' + StdView());
    end;

    // LT VTM Obs.Two when source and target share one table and clearing the source keeps the rows.
    local procedure Shared(): Text
    begin
        exit('new[' + Std() + '] old[' + Std() + '] insNew(old=4,new=4) insOld(new=5,old=5) clrOld(new=5)');
    end;

    // ---- Source forms ----

    [Test]
    procedure SourceProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Observer.Observe('with_parameter', H.Move(0));
        Observer.Observe('local_procedure', H.Move(8));
        Observer.Observe('local_codeunit_variable', H.Move(11));
        V := B.Build(3);
        Observer.Observe('in_test_codeunit', O.One(V));
        Observer.Expect('with_parameter', Std() + ' ins=4');
        Observer.Expect('local_procedure', Std());
        Observer.Expect('local_codeunit_variable', Std());
        Observer.Expect('in_test_codeunit', Std());
        Observer.Verify();
    end;

    [Test]
    procedure SourceLocalAndGlobalVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('local', H.Move(1));
        Observer.Observe('global', H.Move(2));
        Observer.Expect('local', Shared());
        Observer.Expect('global', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure SourceByValueAndVarParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('by_value', H.Move(3));
        Observer.Observe('by_var', H.Move(4));
        Observer.Expect('by_value', Shared() + ' callerAfter=5');
        Observer.Expect('by_var', Shared() + ' callerAfter=norec');
        Observer.Verify();
    end;

    [Test]
    procedure SourceArrayElementAndTernary()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        A: array[2] of Variant;
    begin
        Observer.Observe('element', H.Move(5));
        Observer.Observe('ternary', H.Move(12));
        A[1] := B.Build(3);
        V := A[1];
        Observer.Observe('element_in_test_codeunit', O.Two(V, A[1]));
        Observer.Expect('element', Shared());
        Observer.Expect('ternary', Shared());
        Observer.Expect('element_in_test_codeunit', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure SourceExitOfAParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('exit_by_value_parameter', H.Move(13));
        Observer.Observe('exit_var_parameter', H.Move(14));
        Observer.Expect('exit_by_value_parameter', Shared());
        Observer.Expect('exit_var_parameter', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure SourceExitOfALocalAndAGlobalVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('exit_local_out_of_scope', H.Move(15));
        Observer.Observe('exit_global_held', H.Move(9));
        Observer.Expect('exit_local_out_of_scope', Std() + ' ins=4');
        Observer.Expect('exit_global_held', Std() + ' ins(held n=4 t=Yes pos=2 view=' + StdView() + ')');
        Observer.Verify();
    end;

    [Test]
    procedure SourceInterfaceAndNamedReturnValue()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Observer.Observe('interface', H.Move(10));
        V := NamedSource();
        Observer.Observe('named_return', O.One(V));
        Observer.Expect('interface', Std() + ' ins=4');
        Observer.Expect('named_return', 'n=4 t=Yes pos=2 view=' + StdView());
        Observer.Verify();
    end;

    local procedure NamedSource() R: Variant
    var
        V: Variant;
    begin
        R := B.Build(3);
        V := R;
        O.Ins(V, 31);
        R := V;
    end;

    [Test]
    procedure SourcePageAndReportResult()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "LT VTM Page";
        R: Report "LT VTM Report";
        V: Variant;
        W: Variant;
    begin
        V := P.Build();
        Observer.Observe('page', O.One(V));
        W := R.Build();
        Observer.Observe('report', O.One(W));
        Observer.Expect('page', Std());
        Observer.Expect('report', Std());
        Observer.Verify();
    end;

    // ---- Target forms ----

    [Test]
    procedure TargetArrayElementAndGlobal()
    var
        Observer: Codeunit "Probe Observer";
        A: array[2] of Variant;
    begin
        Observer.Observe('local_into_element', H.Move(6));
        Observer.Observe('local_into_global', H.Move(7));
        G := B.Build(3);
        G2 := G;
        Observer.Observe('global_into_global', O.Two(G2, G));
        A[1] := B.Build(3);
        A[2] := A[1];
        Observer.Observe('element_into_element', O.Two(A[2], A[1]));
        Observer.Expect('local_into_element', Shared());
        Observer.Expect('local_into_global', Shared());
        Observer.Expect('global_into_global', Shared());
        Observer.Expect('element_into_element', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure TargetParameterAndNamedReturnValue()
    var
        Observer: Codeunit "Probe Observer";
        W1: Variant;
        V1: Variant;
        W2: Variant;
        V2: Variant;
        W3: Variant;
        V3: Variant;
    begin
        W1 := B.Build(3);
        V1 := 1;
        Observer.Observe('by_value_parameter', IntoByValueTarget(V1, W1));
        W2 := B.Build(3);
        IntoVarTarget(V2, W2);
        Observer.Observe('var_parameter_seen_by_caller', O.Two(V2, W2));
        W3 := B.Build(3);
        V3 := Named(W3);
        Observer.Observe('named_return', O.Two(V3, W3));
        Observer.Expect('by_value_parameter', Shared());
        Observer.Expect('var_parameter_seen_by_caller', Shared());
        Observer.Expect('named_return', Shared());
        Observer.Verify();
    end;

    local procedure IntoByValueTarget(P: Variant; var W: Variant) T: Text
    begin
        P := W;
        T := O.Two(P, W);
    end;

    local procedure IntoVarTarget(var P: Variant; W: Variant)
    begin
        P := W;
    end;

    local procedure Named(var W: Variant) R: Variant
    begin
        R := W;
    end;

    [Test]
    procedure TargetAlreadyHoldsAnotherValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('reassigned', H.Move(23));
        Observer.Expect('reassigned', Std() + ' then[n=4 t=Yes pos=2 view=' + StdView() + '] W=3');
        Observer.Verify();
    end;

    // ---- The rows: source reassigned, DeleteAll, a holder cleared, self assignment ----

    [Test]
    procedure SourceReassignedRowsDeletedAndHolderCleared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('chain', H.Move(24));
        Observer.Expect('chain', 'V=3 A=3 emptied A=0 clrV A=0');
        Observer.Verify();
    end;

    [Test]
    procedure SelfAssignment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('self', H.Move(25));
        Observer.Expect('self', Std());
        Observer.Verify();
    end;

    // ---- Holder kinds (a normal codeunit and a test codeunit are above) ----

    [Test]
    procedure HolderSingleInstanceCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', S.Move(0));
        Observer.Observe('local_into_local', S.Move(1));
        Observer.Observe('by_value_parameter', S.Move(3));
        Observer.Observe('local_into_global', S.Move(7));
        Observer.Expect('result', Std());
        Observer.Expect('local_into_local', Shared());
        Observer.Expect('by_value_parameter', Shared());
        Observer.Expect('local_into_global', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure HolderPageProcedure()
    var
        Observer: Codeunit "Probe Observer";
        P0: Page "LT VTM Page";
        P1: Page "LT VTM Page";
        P3: Page "LT VTM Page";
        P7: Page "LT VTM Page";
    begin
        Observer.Observe('result', P0.Move(0));
        Observer.Observe('local_into_local', P1.Move(1));
        Observer.Observe('by_value_parameter', P3.Move(3));
        Observer.Observe('local_into_global', P7.Move(7));
        Observer.Expect('result', Std());
        Observer.Expect('local_into_local', Shared());
        Observer.Expect('by_value_parameter', Shared());
        Observer.Expect('local_into_global', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure HolderReportProcedure()
    var
        Observer: Codeunit "Probe Observer";
        R0: Report "LT VTM Report";
        R1: Report "LT VTM Report";
        R3: Report "LT VTM Report";
        R7: Report "LT VTM Report";
    begin
        Observer.Observe('result', R0.Move(0));
        Observer.Observe('local_into_local', R1.Move(1));
        Observer.Observe('by_value_parameter', R3.Move(3));
        Observer.Observe('local_into_global', R7.Move(7));
        Observer.Expect('result', Std());
        Observer.Expect('local_into_local', Shared());
        Observer.Expect('by_value_parameter', Shared());
        Observer.Expect('local_into_global', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure HolderReportTrigger()
    var
        Observer: Codeunit "Probe Observer";
        R: Report "LT VTM Report";
    begin
        asserterror R.Run();
        Observer.Observe('onprereport', GetLastErrorText());
        Observer.Expect('onprereport', Shared());
        Observer.Verify();
    end;

    [Test]
    procedure HolderTableTrigger()
    var
        TriggerRow: Record "LT VTM Trigger Row";
        Observer: Codeunit "Probe Observer";
    begin
        asserterror TriggerRow.Insert(true);
        Observer.Observe('oninsert', GetLastErrorText());
        Observer.Expect('oninsert', Shared());
        Observer.Verify();
    end;
}
