// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app), DecimalCutValues.al
// Probe: values, rows and versions are in the header of DecimalCutValues.al.
// Facts: a query filter (SetRange, SetFilter or DataItemTableFilter) compares the cut value with every column. An equality filter with more
//   than 20 decimals on the whole primary key finds the row, unlike a record Find.
// BC versions: 27+

query 74911 "DKV Single Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Single")
        {
            column(Id; Id) { }
            column(Dc; Dc) { }
            column(Nk; Nk) { }
        }
    }
}

query 74912 "DKV Pair Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Pair")
        {
            column(Id; Id) { }
            column(Dc; Dc) { }
        }
    }
}

query 74913 "DKV PK Const Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Single")
        {
            DataItemTableFilter = Dc = const(0.0000000000123456789199999999);
            column(Id; Id) { }
        }
    }
}

query 74914 "DKV PK Range Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Single")
        {
            DataItemTableFilter = Dc = filter(>= 0.0000000000123456789199999999);
            column(Id; Id) { }
        }
    }
}

query 74915 "DKV NK Const Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Single")
        {
            DataItemTableFilter = Nk = const(0.0000000000123456789199999999);
            column(Id; Id) { }
        }
    }
}

query 74916 "DKV NK Range Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Single")
        {
            DataItemTableFilter = Nk = filter(>= 0.0000000000123456789199999999);
            column(Id; Id) { }
        }
    }
}

query 74917 "DKV Part Const Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Pair")
        {
            DataItemTableFilter = Dc = const(0.0000000000123456789199999999);
            column(Id; Id) { }
        }
    }
}

query 74918 "DKV Part Range Query"
{
    OrderBy = ascending(Id);

    elements
    {
        dataitem(Item; "DKV Pair")
        {
            DataItemTableFilter = Dc = filter(>= 0.0000000000123456789199999999);
            column(Id; Id) { }
        }
    }
}

codeunit 74919 "DKV Query Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: Codeunit "DKV Values";

    local procedure SingleRows(Column: Text; F: Integer) S: Text
    var
        Q: Query "DKV Single Query";
    begin
        if Column = 'PK' then
            case F of
                1:
                    Q.SetRange(Dc, V.L());
                2:
                    Q.SetRange(Dc, V.E());
                3:
                    Q.SetRange(Dc, V.D());
                4:
                    Q.SetFilter(Dc, '>=%1', V.L());
                5:
                    Q.SetFilter(Dc, '<%1', V.L());
            end
        else
            case F of
                1:
                    Q.SetRange(Nk, V.L());
                2:
                    Q.SetRange(Nk, V.E());
                3:
                    Q.SetRange(Nk, V.D());
                4:
                    Q.SetFilter(Nk, '>=%1', V.L());
                5:
                    Q.SetFilter(Nk, '<%1', V.L());
            end;
        Q.Open();
        while Q.Read() do
            S += Format(Q.Id);
        Q.Close();
    end;

    local procedure PairRows(F: Integer) S: Text
    var
        Q: Query "DKV Pair Query";
    begin
        case F of
            1:
                Q.SetRange(Dc, V.L());
            2:
                Q.SetRange(Dc, V.E());
            3:
                Q.SetRange(Dc, V.D());
            4:
                Q.SetFilter(Dc, '>=%1', V.L());
            5:
                Q.SetFilter(Dc, '<%1', V.L());
        end;
        Q.Open();
        while Q.Read() do
            S += Format(Q.Id);
        Q.Close();
    end;

    local procedure RunFilters(Column: Text)
    var
        F: Integer;
    begin
        V.Seed();
        for F := 1 to 5 do
            if Column = 'PART' then
                Observer.Observe(V.FilterName(F), PairRows(F))
            else
                Observer.Observe(V.FilterName(F), SingleRows(Column, F));
        // The same rows for every column.
        Observer.Expect('eqL', '2');
        Observer.Expect('eqE', '2');
        Observer.Expect('eqD', '2');
        Observer.Expect('geL', '23');
        Observer.Expect('ltL', '1');
    end;

    [Test]
    procedure Filter_WholePrimaryKey()
    begin
        RunFilters('PK');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_FieldInNoKey()
    begin
        RunFilters('NK');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_FirstOfTwoKeyFields()
    begin
        RunFilters('PART');
        Observer.Verify();
    end;

    [Test]
    procedure DataItemTableFilter_WholePrimaryKey()
    var
        Equal: Query "DKV PK Const Query";
        AtLeast: Query "DKV PK Range Query";
        S: Text;
    begin
        V.Seed();
        Equal.Open();
        while Equal.Read() do
            S += Format(Equal.Id);
        Observer.Observe('eqL', S);
        S := '';
        AtLeast.Open();
        while AtLeast.Read() do
            S += Format(AtLeast.Id);
        Observer.Observe('geL', S);
        Observer.Expect('eqL', '2');
        Observer.Expect('geL', '23');
        Observer.Verify();
    end;

    [Test]
    procedure DataItemTableFilter_FieldInNoKey()
    var
        Equal: Query "DKV NK Const Query";
        AtLeast: Query "DKV NK Range Query";
        S: Text;
    begin
        V.Seed();
        Equal.Open();
        while Equal.Read() do
            S += Format(Equal.Id);
        Observer.Observe('eqL', S);
        S := '';
        AtLeast.Open();
        while AtLeast.Read() do
            S += Format(AtLeast.Id);
        Observer.Observe('geL', S);
        Observer.Expect('eqL', '2');
        Observer.Expect('geL', '23');
        Observer.Verify();
    end;

    [Test]
    procedure DataItemTableFilter_FirstOfTwoKeyFields()
    var
        Equal: Query "DKV Part Const Query";
        AtLeast: Query "DKV Part Range Query";
        S: Text;
    begin
        V.Seed();
        Equal.Open();
        while Equal.Read() do
            S += Format(Equal.Id);
        Observer.Observe('eqL', S);
        S := '';
        AtLeast.Open();
        while AtLeast.Read() do
            S += Format(AtLeast.Id);
        Observer.Observe('geL', S);
        Observer.Expect('eqL', '2');
        Observer.Expect('geL', '23');
        Observer.Verify();
    end;
}
