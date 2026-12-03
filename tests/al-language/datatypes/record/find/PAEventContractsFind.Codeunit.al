// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56281 "PA Event Contracts Find"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Start(var L: Codeunit "PA Ev Log")
    var
        R: Record "PA Ev Row";
    begin
        R.DeleteAll();
        L.Reset();
    end;

    local procedure Seed(Id: Integer; Name: Text[30])
    var
        R: Record "PA Ev Row";
    begin
        R.Id := Id;
        R.Name := Name;
        R.Insert(false);
    end;

    [Test]
    procedure Find_NeighbourSearch_PrimaryKey()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(10, 'a');
        Seed(20, 'b');
        Seed(30, 'c');
        O.Observe('15_ge', FindForm(15, '=>'));
        O.Observe('15_le', FindForm(15, '=<'));
        O.Observe('15_both', FindForm(15, '=><'));
        O.Observe('20_ge', FindForm(20, '=>'));
        O.Observe('20_le', FindForm(20, '=<'));
        O.Observe('20_both', FindForm(20, '=><'));
        O.Observe('5_le', FindForm(5, '=<'));
        O.Observe('5_ge', FindForm(5, '=>'));
        O.Observe('5_both', FindForm(5, '=><'));
        O.Observe('35_ge', FindForm(35, '=>'));
        O.Observe('35_le', FindForm(35, '=<'));
        O.Observe('35_both', FindForm(35, '=><'));
        O.Observe('25_both_tie_neighbours_5_each', FindForm(25, '=><'));
        O.Observe('equal_20', FindForm(20, '='));
        O.Observe('equal_15', FindForm(15, '='));
        O.Observe('minus_first', FindForm(0, '-'));
        O.Observe('plus_last', FindForm(0, '+'));
        O.Observe('gt', FindForm(20, '>'));
        O.Observe('lt', FindForm(20, '<'));
        O.Expect('15_ge', 'found id=20');
        O.Expect('15_le', 'found id=10');
        O.Expect('15_both', 'found id=20');
        O.Expect('20_ge', 'found id=20');
        O.Expect('20_le', 'found id=20');
        O.Expect('20_both', 'found id=20');
        O.Expect('5_le', 'not found, id=5');
        O.Expect('5_ge', 'found id=10');
        O.Expect('5_both', 'found id=10');
        O.Expect('35_ge', 'not found, id=35');
        O.Expect('35_le', 'found id=30');
        O.Expect('35_both', 'found id=30');
        O.Expect('25_both_tie_neighbours_5_each', 'found id=30');
        O.Expect('equal_20', 'found id=20');
        O.Expect('equal_15', 'not found, id=15');
        O.Expect('minus_first', 'found id=10');
        O.Expect('plus_last', 'found id=30');
        O.Expect('gt', 'found id=30');
        O.Expect('lt', 'found id=10');
        O.Verify();
    end;

    local procedure FindForm(Id: Integer; Which: Text): Text
    var
        R: Record "PA Ev Row";
    begin
        R.Id := Id;
        if R.Find(Which) then
            exit('found id=' + Format(R.Id));
        exit('not found, id=' + Format(R.Id));
    end;

    [Test]
    procedure Find_NeighbourSearch_WithFilterAndOtherKey()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        Seed(10, 'c');
        Seed(20, 'b');
        Seed(30, 'a');
        R.SetRange(Id, 10, 20);
        R.Id := 25;
        O.Observe('filtered_25_le', TryFind(R, '=<'));
        R.Id := 25;
        O.Observe('filtered_25_ge', TryFind(R, '=>'));
        R.Id := 15;
        O.Observe('filtered_15_both', TryFind(R, '=><'));
        R.Reset();
        R.SetCurrentKey(Name);
        R.Name := 'bb';
        O.Observe('key_name_bb_ge', TryFind(R, '=>'));
        R.Name := 'bb';
        O.Observe('key_name_bb_le', TryFind(R, '=<'));
        R.Name := 'bb';
        O.Observe('key_name_bb_both', TryFind(R, '=><'));
        R.Reset();
        R.SetAscending(Id, false);
        R.Id := 15;
        O.Observe('descending_15_ge', TryFind(R, '=>'));
        R.Id := 15;
        O.Observe('descending_15_le', TryFind(R, '=<'));
        O.Expect('filtered_25_le', 'found id=20 name=b');
        O.Expect('filtered_25_ge', 'not found id=25');
        O.Expect('filtered_15_both', 'found id=20 name=b');
        O.Expect('key_name_bb_ge', 'found id=10 name=c');
        O.Expect('key_name_bb_le', 'found id=20 name=b');
        O.Expect('key_name_bb_both', 'found id=10 name=c');
        O.Expect('descending_15_ge', 'found id=10 name=c');
        O.Expect('descending_15_le', 'found id=20 name=b');
        O.Verify();
    end;

    local procedure TryFind(var R: Record "PA Ev Row"; Which: Text): Text
    var
        Res: Text;
    begin
        if TryFindF(R, Which, Res) then
            exit(Res);
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryFindF(var R: Record "PA Ev Row"; Which: Text; var Res: Text)
    begin
        if R.Find(Which) then
            Res := 'found id=' + Format(R.Id) + ' name=' + R.Name
        else
            Res := 'not found id=' + Format(R.Id);
    end;
}
