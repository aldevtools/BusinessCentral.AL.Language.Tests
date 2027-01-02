// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineKeysObjects.al
// What is pinned: a Worksheet on a temporary record, filtered by header controls inside a modal page: which lines the
//   action SelectAll takes after each filter, and the RunModal result.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80156 "HFS Receive"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        DocNo: Code[20];
        ItemNo: Code[20];
        DueDate: Date;

    local procedure Initialize(var L: Record "HFS Line" temporary; D: Code[20]; I: Code[20]; T: Date)
    var
        N: Integer;
    begin
        for N := 1 to 10 do begin
            L.Doc := 'D' + Format(1 + (N - 1) div 5);
            L."Line No." := N * 10;
            L.Item := 'I' + Format(N mod 5);
            L.Vendor := 'V';
            if N in [3, 8] then
                L.Due := 20260104D
            else
                L.Due := 20260110D;
            L.Insert();
        end;
        DocNo := D;
        ItemNo := I;
        DueDate := T;
        if L.FindSet() then;
    end;

    local procedure Selected(var S: Record "HFS Line" temporary) Result: Text
    begin
        if S.FindSet() then
            repeat
                Result += S.Doc + '/' + Format(S."Line No.") + ',';
            until S.Next() = 0;
    end;

    [ModalPageHandler]
    procedure PickH(var P: TestPage "HFS Receive")
    begin
        if DocNo <> '' then
            P.DocF.SetValue(DocNo);
        if ItemNo <> '' then
            P.ItemF.SetValue(ItemNo);
        if DueDate <> 0D then
            P.DueF.SetValue(DueDate);
        P.SelectAll.Invoke();
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('PickH')]
    procedure Purch_Key()
    // CLAIM: page Receive on 10 temporary lines; in the modal page the header filters document D2, SelectAll, OK: the result and the selection.
    var
        L: Record "HFS Line" temporary;
        S: Record "HFS Line" temporary;
        P: Page "HFS Receive";
    begin
        Initialize(L, 'D2', '', 0D);
        P.LookupMode(true);
        P.SetVendor('V');
        P.SetLines(L);
        P.Editable(true);
        Observer.Observe('result', Format(P.RunModal()));
        P.GetSel(S);
        Observer.Observe('selected', Selected(S));
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('selected', 'D2/60,D2/70,D2/80,D2/90,D2/100,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickH')]
    procedure Purch_KeyFirst()
    // CLAIM: page Receive on 10 temporary lines; in the modal page the header filters document D1, SelectAll, OK: the result and the selection.
    var
        L: Record "HFS Line" temporary;
        S: Record "HFS Line" temporary;
        P: Page "HFS Receive";
    begin
        Initialize(L, 'D1', '', 0D);
        P.LookupMode(true);
        P.SetVendor('V');
        P.SetLines(L);
        P.Editable(true);
        Observer.Observe('result', Format(P.RunModal()));
        P.GetSel(S);
        Observer.Observe('selected', Selected(S));
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('selected', 'D1/10,D1/20,D1/30,D1/40,D1/50,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickH')]
    procedure Purch_Date()
    // CLAIM: page Receive on 10 temporary lines; in the modal page the header filters due date up to 20260105D, SelectAll, OK: the result and the selection.
    var
        L: Record "HFS Line" temporary;
        S: Record "HFS Line" temporary;
        P: Page "HFS Receive";
    begin
        Initialize(L, '', '', 20260105D);
        P.LookupMode(true);
        P.SetVendor('V');
        P.SetLines(L);
        P.Editable(true);
        Observer.Observe('result', Format(P.RunModal()));
        P.GetSel(S);
        Observer.Observe('selected', Selected(S));
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('selected', 'D1/30,D2/80,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickH')]
    procedure Purch_Item()
    // CLAIM: page Receive on 10 temporary lines; in the modal page the header filters item I2, SelectAll, OK: the result and the selection.
    var
        L: Record "HFS Line" temporary;
        S: Record "HFS Line" temporary;
        P: Page "HFS Receive";
    begin
        Initialize(L, '', 'I2', 0D);
        P.LookupMode(true);
        P.SetVendor('V');
        P.SetLines(L);
        P.Editable(true);
        Observer.Observe('result', Format(P.RunModal()));
        P.GetSel(S);
        Observer.Observe('selected', Selected(S));
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('selected', 'D1/20,D2/70,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickH')]
    procedure Purch_KeyDate()
    // CLAIM: page Receive on 10 temporary lines; in the modal page the header filters document D2, due date up to 20260106D, SelectAll, OK: the result and the selection.
    var
        L: Record "HFS Line" temporary;
        S: Record "HFS Line" temporary;
        P: Page "HFS Receive";
    begin
        Initialize(L, 'D2', '', 20260106D);
        P.LookupMode(true);
        P.SetVendor('V');
        P.SetLines(L);
        P.Editable(true);
        Observer.Observe('result', Format(P.RunModal()));
        P.GetSel(S);
        Observer.Observe('selected', Selected(S));
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('selected', 'D2/80,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickH')]
    procedure Purch_None()
    // CLAIM: page Receive on 10 temporary lines; in the modal page the header filters document D9, SelectAll, OK: the result and the selection.
    var
        L: Record "HFS Line" temporary;
        S: Record "HFS Line" temporary;
        P: Page "HFS Receive";
        Result: Action;
    begin
        Initialize(L, 'D9', '', 0D);
        P.LookupMode(true);
        P.SetVendor('V');
        P.SetLines(L);
        P.Editable(true);
        asserterror Result := P.RunModal();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'The built-in action = OK is not found on the page.');
        Observer.Verify();
    end;
}
