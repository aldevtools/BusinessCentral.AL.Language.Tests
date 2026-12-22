// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 88165..88169 (BSR Line, BSR Log, BSR Publisher, BSR Subscribers,
//   BSR By Value SetRange Tests)
// local object: the SetRange an event subscriber calls on its by-value Record parameter, and what it reaches, is what is under test.
// Probe (al-runner issue 6924, the sixth site of the refusal 'Record.SetRange(): a record handed by value whose view the probe did
//   not measure'): the shape of Base Application codeunit 57 "Document Totals".CalculateSalesPageTotals raising
//   OnAfterSalesLineSetFilters(var TotalSalesLine; SalesLine) with a partner suite subscriber that declares the two parameters in
//   the other order (bound by name) and calls SetRange on its by-value copy, which it never reads afterwards.
//   The publisher here: a local, non-temporary line record gets two SetRange in filter group 0 and FindFirst, is handed var twice,
//   then by value to an IntegrationEvent(false, false) whose first parameter is a var record of the same table (a second local record
//   with the same two filters, no row read). Cells (one subscriber acts per cell, the others exit on the log's mode):
//   - Copy_DeclaredOrder: the subscriber declares (var Total; Line) and calls SetRange(Alt, false) on the by-value Line;
//   - Copy_SwappedOrder: the subscriber declares (Line; var Total), bound by name, and does the same;
//   - Var_DeclaredOrder_Control and Var_SwappedOrder_Control: the same two subscribers call SetRange(Alt, false) on the var Total.
//   Readings: in the subscriber, the copy before and after its SetRange (GetFilters, Count, the current row's key fields) and the var
//   record after the subscriber's SetRange; in the publisher after the raise, its line and its total record (GetFilters, Count,
//   current row's key fields). Rows: five, three of document type 1 'D1' (Alt No, Yes, No), one of 1 'D2', one of 2 'D1'.
// Measured on BC 27.5, 28.5 and 29.0 (identical values, corpus CI run 47850546222; the prediction from ByValueSubscriberView.al and
//   ByValueHandOnView.al held): the by-value copy holds the row's fields and the view of a fresh record (no filters, Count 5),
//   its SetRange filters only the copy (Count 3, current row kept), and neither publisher record changes; in the controls the var
//   record and the publisher's total carry the third filter (Count 2).
// Not measured: SetFilter, SetCurrentKey, Reset or a find on the copy; a temporary publisher record; a by-value parameter of another
//   table next to the var one.
// BC versions: 27, 28, 29 by CI

table 88165 "BSR Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Type"; Integer) { }
        field(2; "Doc No"; Code[10]) { }
        field(3; "Line No"; Integer) { }
        field(4; Alt; Boolean) { }
    }

    keys
    {
        key(PK; "Doc Type", "Doc No", "Line No") { Clustered = true; }
    }
}

// local object: the readings of the subscribers and the publisher, in the order they are taken.
codeunit 88166 "BSR Log"
{
    SingleInstance = true;

    var
        Names: List of [Text];
        Values: List of [Text];
        CurrentMode: Text;

    procedure Start(NewMode: Text)
    begin
        Clear(Names);
        Clear(Values);
        CurrentMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurrentMode);
    end;

    procedure Put(Name: Text; var Line: Record "BSR Line")
    begin
        Names.Add(Name);
        Values.Add(StrSubstNo('filters=[%1] count=%2 row=%3/%4/%5', Line.GetFilters(), Line.Count(), Line."Doc Type", Line."Doc No", Line."Line No"));
    end;

    procedure Size(): Integer
    begin
        exit(Names.Count());
    end;

    procedure Name(Index: Integer): Text
    begin
        exit(Names.Get(Index));
    end;

    procedure Value(Index: Integer): Text
    begin
        exit(Values.Get(Index));
    end;
}

// local object: the publisher, the Document Totals shape.
codeunit 88167 "BSR Publisher"
{
    procedure RaiseTotals()
    var
        Line: Record "BSR Line";
    begin
        Line.SetRange("Doc No", 'D1');
        Line.SetRange("Doc Type", 1);
        Line.FindFirst();
        HandOn(Line);
    end;

    local procedure HandOn(var Line: Record "BSR Line")
    var
        Total: Record "BSR Line";
    begin
        CalcTotals(Total, Line);
    end;

    local procedure CalcTotals(var Total: Record "BSR Line"; var Line: Record "BSR Line")
    var
        Total2: Record "BSR Line";
        Log: Codeunit "BSR Log";
    begin
        Total2 := Total;
        Total2.SetRange("Doc Type", Line."Doc Type");
        Total2.SetRange("Doc No", Line."Doc No");
        OnAfterLineSetFilters(Total2, Line);
        Log.Put('caller line', Line);
        Log.Put('caller total', Total2);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterLineSetFilters(var TotalLine: Record "BSR Line"; Line: Record "BSR Line")
    begin
    end;
}

// local object: the subscribers, one per declaration order; the log's mode says which acts and on which record.
codeunit 88168 "BSR Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BSR Publisher", 'OnAfterLineSetFilters', '', false, false)]
    local procedure DeclaredOrder(var TotalLine: Record "BSR Line"; Line: Record "BSR Line")
    var
        Log: Codeunit "BSR Log";
    begin
        case Log.Mode() of
            'copy declared':
                begin
                    Log.Put('copy before', Line);
                    Line.SetRange(Alt, false);
                    Log.Put('copy after', Line);
                    Log.Put('var after', TotalLine);
                end;
            'var declared':
                begin
                    Log.Put('copy before', Line);
                    TotalLine.SetRange(Alt, false);
                    Log.Put('copy after', Line);
                    Log.Put('var after', TotalLine);
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BSR Publisher", 'OnAfterLineSetFilters', '', false, false)]
    local procedure SwappedOrder(Line: Record "BSR Line"; var TotalLine: Record "BSR Line")
    var
        Log: Codeunit "BSR Log";
    begin
        case Log.Mode() of
            'copy swapped':
                begin
                    Log.Put('copy before', Line);
                    Line.SetRange(Alt, false);
                    Log.Put('copy after', Line);
                    Log.Put('var after', TotalLine);
                end;
            'var swapped':
                begin
                    Log.Put('copy before', Line);
                    TotalLine.SetRange(Alt, false);
                    Log.Put('copy after', Line);
                    Log.Put('var after', TotalLine);
                end;
        end;
    end;
}

codeunit 88169 "BSR By Value SetRange Tests"
{
    Subtype = Test;

    local procedure Insert(DocType: Integer; DocNo: Code[10]; LineNo: Integer; IsAlt: Boolean)
    var
        Line: Record "BSR Line";
    begin
        Line."Doc Type" := DocType;
        Line."Doc No" := DocNo;
        Line."Line No" := LineNo;
        Line.Alt := IsAlt;
        Line.Insert();
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Mode: Text)
    var
        Line: Record "BSR Line";
        Log: Codeunit "BSR Log";
        Publisher: Codeunit "BSR Publisher";
        Index: Integer;
    begin
        Line.DeleteAll();
        Insert(1, 'D1', 10, false);
        Insert(1, 'D1', 20, true);
        Insert(1, 'D1', 30, false);
        Insert(1, 'D2', 10, false);
        Insert(2, 'D1', 10, true);
        Log.Start(Mode);
        Publisher.RaiseTotals();
        for Index := 1 to Log.Size() do
            Observer.Observe(Log.Name(Index), Log.Value(Index));
        Log.Start('');
    end;

    local procedure ExpectCopy(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('copy before', 'filters=[] count=5 row=1/D1/10');
        Observer.Expect('copy after', 'filters=[Alt: No] count=3 row=1/D1/10');
        Observer.Expect('var after', 'filters=[Doc Type: 1, Doc No: D1] count=3 row=0//0');
        Observer.Expect('caller line', 'filters=[Doc Type: 1, Doc No: D1] count=3 row=1/D1/10');
        Observer.Expect('caller total', 'filters=[Doc Type: 1, Doc No: D1] count=3 row=0//0');
    end;

    local procedure ExpectVar(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('copy before', 'filters=[] count=5 row=1/D1/10');
        Observer.Expect('copy after', 'filters=[] count=5 row=1/D1/10');
        Observer.Expect('var after', 'filters=[Doc Type: 1, Doc No: D1, Alt: No] count=2 row=0//0');
        Observer.Expect('caller line', 'filters=[Doc Type: 1, Doc No: D1] count=3 row=1/D1/10');
        Observer.Expect('caller total', 'filters=[Doc Type: 1, Doc No: D1, Alt: No] count=2 row=0//0');
    end;

    [Test]
    procedure Copy_DeclaredOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'copy declared');
        ExpectCopy(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Copy_SwappedOrder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'copy swapped');
        ExpectCopy(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Var_DeclaredOrder_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'var declared');
        ExpectVar(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Var_SwappedOrder_Control()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'var swapped');
        ExpectVar(Observer);
        Observer.Verify();
    end;
}
