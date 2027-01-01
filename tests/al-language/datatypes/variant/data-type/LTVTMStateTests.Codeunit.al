// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LTVTMObjects.al (tables 96950-96952, codeunits 96950-96955)
// Probe: the expected texts are what a local BC 28.5 did with the same code; the other BC versions are checked by the corpus CI matrix.
// Facts (al-runner issue 12399): the Variants that share a temporary table each keep their own record state. Filters,
//   the filter group, key, order, marks, position and ReadIsolation travel with the move; a later filter or position
//   change through one holder does not change another. exit(global temporary record) into a Variant shares that record's
//   table, as does a record variable passed to a Variant parameter. Events with a var temporary record parameter and
//   TableType = Temporary are included. The plain moves are in codeunit 96956.
// BC versions: 27 - 29

codeunit 96957 "LT VTM State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H: Codeunit "LT VTM Holder";
        O: Codeunit "LT VTM Obs";

    local procedure StdView(): Text
    begin
        exit('VERSION(1) SORTING(Field1) WHERE(Field1=1(1..99))');
    end;

    [Test]
    procedure RecordVariableToVariantParameterSharesTheTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('record_variable', H.Move(16));
        Observer.Expect('record_variable', 'V[n=2 t=Yes pos=2 view=VERSION(1) SORTING(Field1)] ins(V=3,P=3) tmpAfter=3 tmpFilters=');
        Observer.Verify();
    end;

    [Test]
    procedure ExitOfAGlobalTemporaryRecordSharesTheTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('global_record', H.Move(17));
        Observer.Expect('global_record', 'n=2 t=Yes pos=2 view=VERSION(1) SORTING(Field1) ins=3 glob=3');
        Observer.Verify();
    end;

    [Test]
    procedure TableTypeTemporary()
    var
        Observer: Codeunit "Probe Observer";
        Std: Text;
    begin
        Std := 'n=2 t=Yes pos=2 view=VERSION(1) SORTING(Field1)';
        Observer.Observe('tabletype', H.Move(22));
        Observer.Expect('tabletype', 'new[' + Std + '] old[' + Std + '] insNew(old=3,new=3) insOld(new=4,old=4) clrOld(new=4)');
        Observer.Verify();
    end;

    [Test]
    procedure FilterGroupKeyOrderAndMarksTravel()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
    begin
        Seen := 'n=2 t=Yes pos=3 view=VERSION(1) SORTING(Field2) ORDER(1)';
        Observer.Observe('state', H.Move(21));
        Observer.Expect('state', 'W[' + Seen + '] V[' + Seen + ']');
        Observer.Verify();
    end;

    [Test]
    procedure CurrentFilterGroupAndReadIsolationTravel()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT VTM Row" temporary;
    begin
        Tmp.Id := 1;
        Tmp.Insert();
        Tmp.Id := 2;
        Tmp.Insert();
        Tmp.FilterGroup(3);
        Tmp.SetFilter(Id, '2');
        Tmp.SetLoadFields(Amount);
        Tmp.ReadIsolation := IsolationLevel::ReadUncommitted;
        Tmp.SetCurrentKey(Amount);
        Tmp.SetAscending(Amount, false);
        Observer.Observe('states', States(Tmp));
        Observer.Expect('states', 'n=1 fg=3 iso=ReadUncommitted view=VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field1=1(2)) ins=3 p=1');
        Observer.Verify();
    end;

    // Removes the filter through the copy; the parameter keeps its own filter.
    local procedure States(P: Variant) T: Text
    var
        V: Variant;
        R: RecordRef;
    begin
        V := P;
        R.GetTable(V);
        T := 'n=' + Format(R.Count()) + ' fg=' + Format(R.FilterGroup()) + ' iso=' + Format(R.ReadIsolation) + ' view=' + R.GetView(false);
        O.Ins(V, 11);
        R.FilterGroup(3);
        R.Field(1).SetRange();
        T += ' ins=' + Format(R.Count()) + ' p=' + O.N(P);
    end;

    [Test]
    procedure EventVarTemporaryRecordParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('subscriber', H.Move(18));
        Observer.Expect('subscriber', 'sub(n=3 f=Id: 1..99 pos=2) after[n=1 t=Yes pos=21 view=VERSION(1) SORTING(Field1) WHERE(Field1=1(21))]');
        Observer.Verify();
    end;

    [Test]
    procedure EventFilterAndPositionStayInOneHolder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('subscriber', H.Move(19));
        Observer.Expect('subscriber', 'sub(n=3 f=Id: 1..99 pos=2) V[n=1 t=Yes pos=21 view=VERSION(1) SORTING(Field1) WHERE(Field1=1(21))] W[n=4 t=Yes pos=2 view=' + StdView() + ']');
        Observer.Verify();
    end;

    [Test]
    procedure EventVarVariantParameter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('subscriber', H.Move(20));
        Observer.Expect('subscriber', 'subvar[n=3 t=Yes pos=2 view=' + StdView() + '] v=4 after=4');
        Observer.Verify();
    end;
}
