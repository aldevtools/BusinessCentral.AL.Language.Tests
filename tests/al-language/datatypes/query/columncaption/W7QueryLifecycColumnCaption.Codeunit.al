// Batch 7 probes: Query Open / SetRange / Read order, writes while a query is open, captions of aggregate columns, SaveAs output. Observe only.
codeunit 56492 "W7 Query Lifecyc ColumnCaption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCaption(var Q: Query "W7 Q Aggregates"; var Result: Text)
    begin
        Result := Q.ColumnCaption(Cnt);
    end;

    [Test]
    procedure ColumnCaption_OfCountAndOtherAggregateColumns()
    var
        Observer: Codeunit "Probe Observer";
        Q: Query "W7 Q Aggregates";
        Plain: Query "W7 Q Plain";
        Caption: Text;
    begin
        Observer.Observe('count caption ok', Format(TryCaption(Q, Caption)));
        Observer.Observe('count caption', Caption);
        Observer.ObserveError('count caption');
        Observer.Observe('count name', Q.ColumnName(Cnt));
        Observer.Observe('sum int caption', Q.ColumnCaption(SumInt));
        Observer.Observe('sum int name', Q.ColumnName(SumInt));
        Observer.Observe('avg dec caption', Q.ColumnCaption(AvgDec));
        Observer.Observe('min dec caption', Q.ColumnCaption(MinDec));
        Observer.Observe('plain Entry caption', Plain.ColumnCaption(Entry));
        Observer.Observe('plain Dup caption', Plain.ColumnCaption(Dup));
        Observer.Observe('plain FIntF caption', Plain.ColumnCaption(FIntF));
        Observer.Expect('count caption ok', 'Yes');
        Observer.Expect('count caption', 'Cnt');
        Observer.Expect('count caption|text', '');
        Observer.Expect('count caption|code', '');
        Observer.Expect('count name', 'Cnt');
        Observer.Expect('sum int caption', 'SumInt');
        Observer.Expect('sum int name', 'SumInt');
        Observer.Expect('avg dec caption', 'AvgDec');
        Observer.Expect('min dec caption', 'MinDec');
        Observer.Expect('plain Entry caption', 'Entry');
        Observer.Expect('plain Dup caption', 'IntF');
        Observer.Expect('plain FIntF caption', 'IntF');
        Observer.Verify();
    end;
}
