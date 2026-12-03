// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P145 Key (74900), LT P145 Text Key (74915)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: FindSet order over a Code primary key and a Text primary key with digit keys, descending order, a Code secondary key, SetFilter/SetRange on a Code field with digit values, Get and Find with keys 10 and 0010
// BC versions: 29 (final facts are added after the measurement)

codeunit 57050 "LT P145 Code Keys General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Rec: Record "LT P145 Key";
        Keys: List of [Text];
        K: Text;
    begin
        Rec.DeleteAll();
        Keys.Add('A9');
        Keys.Add('10');
        Keys.Add('2');
        Keys.Add('1010999');
        Keys.Add('9');
        Keys.Add('A10');
        Keys.Add('0010');
        Keys.Add('109002');
        Keys.Add('010');
        foreach K in Keys do begin
            Rec.Init();
            Rec."Code" := CopyStr(K, 1, 20);
            Rec.Alt := Rec."Code";
            Rec.Txt := CopyStr(K, 1, 20);
            Rec.Insert();
        end;
    end;

    local procedure ListAlt(var Rec: Record "LT P145 Key"): Text
    var
        Result: Text;
    begin
        Rec.SetCurrentKey(Alt);
        if Rec.FindSet() then
            repeat
                Result += Rec."Code" + ',';
            until Rec.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure P145_SecondaryCodeKeyOrder()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P145 Key";
    begin
        Seed();
        Observer.Observe('alt-ascending', ListAlt(Rec));
        Rec.Reset();
        Rec.SetCurrentKey(Alt);
        Rec.Ascending(false);
        Rec.FindSet();
        Observer.Observe('alt-descending-first', Rec."Code");
        Rec.FindLast();
        Observer.Observe('alt-descending-last', Rec."Code");
        Observer.Expect('alt-ascending', '0010,010,10,1010999,109002,2,9,A10,A9,');
        Observer.Expect('alt-descending-first', 'A9');
        Observer.Expect('alt-descending-last', '0010');
        Observer.Verify();
    end;

    [Test]
    procedure P145_TextPrimaryKeyOrder_Contrast()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT P145 Text Key";
        Keys: List of [Text];
        K: Text;
        Result: Text;
    begin
        T.DeleteAll();
        Keys.Add('A9');
        Keys.Add('10');
        Keys.Add('2');
        Keys.Add('1010999');
        Keys.Add('9');
        Keys.Add('A10');
        Keys.Add('0010');
        Keys.Add('109002');
        Keys.Add('010');
        foreach K in Keys do begin
            T.Init();
            T.Id := CopyStr(K, 1, 20);
            T.Insert();
        end;
        if T.FindSet() then
            repeat
                Result += T.Id + ',';
            until T.Next() = 0;
        Observer.Observe('text-key-order', Result);
        Observer.Expect('text-key-order', '0010,010,10,1010999,109002,2,9,A10,A9,');
        Observer.Verify();
    end;
}
