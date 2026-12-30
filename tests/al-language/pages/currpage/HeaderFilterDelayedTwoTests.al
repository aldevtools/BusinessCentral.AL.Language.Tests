// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); HeaderFilterDelayedTwoObjects.al; table "HDF Row" of HeaderFilterDelayedViewsObjects.al
// Probe (al-runner issue 6924): a second header filter changes two filters of filter group 2 at once on a List with DelayedInsert.
//   The page calls CurrPage.Update(false) after each.
// Data: K001 to K041 (Batch 1; K002 has Skip), P001 to P047 (Batch 3, Skip; Sort 301 to 345 and 646 to 647).
//   Filter 112 = Batch 1 and Sort 0..999999; 120 = no Batch filter and Skip true; 130 = Batch 3 and Sort 0..500.
// Observed: each value holds the log since the previous step; the number in front of its name is the step number.
// Log: O = OnOpenPage, W = OnNewRecord, R<n> = OnAfterGetRecord of row n (R1-20 = rows 1 to 20 in that order; RP1-19 = rows P001 to P019),
//   V / v = start / end of the header control's OnValidate, A<n>/<batch> and a<n>/<batch> = start / end of an action with the No. and Batch of Rec.
// Results: measured on BC 28.5.
// Not measured here: filters of two different groups; a filter removed without a new one.

codeunit 90069 "HDF Two Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "HDF Two Log";
        Observer: Codeunit "Probe Observer";
        Step: Integer;

    [Test]
    procedure TwoFiltersChanged_RowStaysInView_KeepsK002()
    // CLAIM: after Next(), a second filter removes the Batch filter and adds a Skip filter: the page stays on K002.
    begin
        SecondFilter(120);
        Observer.Expect('1set', 'R1;V;v;R1-20;R1;R20-40;');
        Observer.Expect('2next', 'K002:');
        Observer.Expect('3set2', 'R2;V;v;R2;RP1-19;R2;RP19-39;');
        Observer.Expect('4shown', 'K002/1:');
        Observer.Expect('5read', 'R2;R2;A2/1;a2/1;R2;R2;RP1-19;R2;RP19-39;');
        Observer.Verify();
    end;

    [Test]
    procedure TwoFiltersChanged_RowLeavesView_ShowsP001()
    // CLAIM: after Next(), a second filter changes the Batch value and the Sort range: K002 leaves the view and the page shows P001.
    begin
        SecondFilter(130);
        Observer.Expect('1set', 'R1;V;v;R1-20;R1;R20-40;');
        Observer.Expect('2next', 'K002:');
        Observer.Expect('3set2', 'R2;V;v;RP1-20;RP1;RP20-40;');
        Observer.Expect('4shown', 'P001/3:');
        Observer.Expect('5read', 'RP1;RP1;AP001/3;aP001/3;RP1;RP1-20;RP1;RP20-40;');
        Observer.Verify();
    end;

    // Filter 112, Next(), then the second filter.
    local procedure SecondFilter(Second: Integer)
    var
        P: TestPage "HDF Two List";
    begin
        Init();
        P.OpenEdit();
        Log.Take();
        P.BatchCtl.SetValue(112);
        Note('set', '');
        P.Next();
        Note('next', P.NoCtl.Value() + ':');
        P.BatchCtl.SetValue(Second);
        Note('set2', '');
        Note('shown', P.NoCtl.Value() + '/' + P.RowBatchCtl.Value() + ':');
        P.ReadRec.Invoke();
        Note('read', '');
        P.Close();
    end;

    local procedure Init()
    var
        R: Record "HDF Row";
        I: Integer;
    begin
        Clear(Observer);
        Log.Start(41);
        // The P rows sort after the K rows, so the page opens on the same rows as with the K rows alone.
        for I := 1 to 45 do
            Flagged(Log.Pad('P', I), 300 + I);
        for I := 46 to 47 do
            Flagged(Log.Pad('P', I), 600 + I);
        R.Get('K002');
        R.Skip := true;
        R.Modify();
        Step := 0;
        Commit();
    end;

    local procedure Flagged(No: Code[20]; Sort: Integer)
    var
        R: Record "HDF Row";
    begin
        Log.AddCode(No, 3, Sort);
        R.Get(No);
        R.Skip := true;
        R.Modify();
    end;

    local procedure Note(Name: Text; Value: Text)
    begin
        Step += 1;
        Observer.Observe(Format(Step) + Name, Value + Log.Take());
    end;
}
