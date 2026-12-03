// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P145 Key (74900), LT P145 Text Key (74915)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: FindSet order over a Code primary key and a Text primary key with digit keys, descending order, a Code secondary key, SetFilter/SetRange on a Code field with digit values, Get and Find with keys 10 and 0010
// BC versions: 29 (final facts are added after the measurement)

codeunit 57051 "LT P145 Code Keys FindSet"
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

    local procedure ListOf(var Rec: Record "LT P145 Key"): Text
    var
        Result: Text;
    begin
        if Rec.FindSet() then
            repeat
                Result += Rec."Code" + ',';
            until Rec.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure P145_PrimaryKeyOrder_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P145 Key";
    begin
        Seed();
        Observer.Observe('ascending', ListOf(Rec));
        Rec.Ascending(false);
        Observer.Observe('descending', ListOf(Rec));
        Rec.Reset();
        Rec.FindFirst();
        Observer.Observe('first', Rec."Code");
        Rec.FindLast();
        Observer.Observe('last', Rec."Code");
        Observer.Observe('count', Format(Rec.Count()));
        Observer.Expect('ascending', '0010,010,10,1010999,109002,2,9,A10,A9,');
        Observer.Expect('descending', 'A9,A10,9,2,109002,1010999,10,010,0010,');
        Observer.Expect('first', '0010');
        Observer.Expect('last', 'A9');
        Observer.Expect('count', '9');
        Observer.Verify();
    end;
}
