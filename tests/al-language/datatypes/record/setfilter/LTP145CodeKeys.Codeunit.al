// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT P145 Key (74900), LT P145 Text Key (74915)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: FindSet order over a Code primary key and a Text primary key with digit keys, descending order, a Code secondary key, SetFilter/SetRange on a Code field with digit values, Get and Find with keys 10 and 0010
// BC versions: 29 (final facts are added after the measurement)

codeunit 74902 "LT P145 Code Keys"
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
    procedure P145_SetFilter_GreaterThan()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P145 Key";
    begin
        Seed();
        Rec.SetFilter("Code", '>%1', '9');
        Observer.Observe('gt-9', ListOf(Rec));
        Rec.SetFilter("Code", '>%1', '10');
        Observer.Observe('gt-10', ListOf(Rec));
        Rec.SetFilter("Code", '>%1', '0010');
        Observer.Observe('gt-0010', ListOf(Rec));
        Rec.SetFilter("Code", '>%1', '109002');
        Observer.Observe('gt-109002', ListOf(Rec));
        Rec.SetFilter("Code", '>%1', '1010999');
        Observer.Observe('gt-1010999', ListOf(Rec));
        Rec.SetFilter("Code", '>%1', 'A9');
        Observer.Observe('gt-A9', ListOf(Rec));
        Rec.SetFilter("Code", '>%1', '2');
        Observer.Observe('gt-2', ListOf(Rec));
        Rec.SetFilter("Code", '>=%1', '10');
        Observer.Observe('ge-10', ListOf(Rec));
        Rec.SetFilter("Code", '<%1', '9');
        Observer.Observe('lt-9', ListOf(Rec));
        Rec.SetFilter("Code", '<%1', '10');
        Observer.Observe('lt-10', ListOf(Rec));
        Rec.SetFilter("Code", '<%1', '109002');
        Observer.Observe('lt-109002', ListOf(Rec));
        Rec.SetFilter("Code", '<=%1', '1010999');
        Observer.Observe('le-1010999', ListOf(Rec));
        Rec.SetFilter("Code", '<%1', 'A10');
        Observer.Observe('lt-A10', ListOf(Rec));
        Observer.Observe('getfilter-last', Rec.GetFilter("Code"));
        Observer.Expect('gt-9', 'A10,A9,');
        Observer.Expect('gt-10', '1010999,109002,2,9,A10,A9,');
        Observer.Expect('gt-0010', '010,10,1010999,109002,2,9,A10,A9,');
        Observer.Expect('gt-109002', '2,9,A10,A9,');
        Observer.Expect('gt-1010999', '109002,2,9,A10,A9,');
        Observer.Expect('gt-A9', '');
        Observer.Expect('gt-2', '9,A10,A9,');
        Observer.Expect('ge-10', '10,1010999,109002,2,9,A10,A9,');
        Observer.Expect('lt-9', '0010,010,10,1010999,109002,2,');
        Observer.Expect('lt-10', '0010,010,');
        Observer.Expect('lt-109002', '0010,010,10,1010999,');
        Observer.Expect('le-1010999', '0010,010,10,1010999,');
        Observer.Expect('lt-A10', '0010,010,10,1010999,109002,2,9,');
        Observer.Expect('getfilter-last', '<A10');
        Observer.Verify();
    end;

    [Test]
    procedure P145_SetFilter_AltKey_GreaterThan()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P145 Key";
    begin
        Seed();
        Rec.SetFilter(Alt, '>%1', '10');
        Observer.Observe('alt-gt-10', ListAlt(Rec));
        Rec.SetFilter(Alt, '>%1', '9');
        Observer.Observe('alt-gt-9', ListAlt(Rec));
        Rec.SetFilter(Alt, '<%1', '10');
        Observer.Observe('alt-lt-10', ListAlt(Rec));
        Rec.SetFilter(Alt, '109002..1010999');
        Observer.Observe('alt-range-pair', ListAlt(Rec));
        Rec.SetFilter(Alt, '9..10');
        Observer.Observe('alt-range-9-10', ListAlt(Rec));
        Rec.SetFilter(Alt, '0010..10');
        Observer.Observe('alt-range-0010-10', ListAlt(Rec));
        Observer.Expect('alt-gt-10', '1010999,109002,2,9,A10,A9,');
        Observer.Expect('alt-gt-9', 'A10,A9,');
        Observer.Expect('alt-lt-10', '0010,010,');
        Observer.Expect('alt-range-pair', '');
        Observer.Expect('alt-range-9-10', '');
        Observer.Expect('alt-range-0010-10', '0010,010,10,');
        Observer.Verify();
    end;

    [Test]
    procedure P145_SetFilter_OrAndWildcard()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P145 Key";
    begin
        Seed();
        Rec.SetFilter("Code", '9|10');
        Observer.Observe('or-9-10', ListOf(Rec));
        Rec.SetFilter("Code", '10|0010');
        Observer.Observe('or-10-0010', ListOf(Rec));
        Rec.SetFilter("Code", '9..10|A9');
        Observer.Observe('range-or', ListOf(Rec));
        Rec.SetFilter("Code", '10*');
        Observer.Observe('wild-10', ListOf(Rec));
        Rec.SetFilter("Code", '*10');
        Observer.Observe('wild-end-10', ListOf(Rec));
        Rec.SetFilter("Code", '1..9');
        Observer.Observe('range-1-9', ListOf(Rec));
        Rec.SetFilter("Code", '>9&<109003');
        Observer.Observe('gt9-and-lt109003', ListOf(Rec));
        Rec.SetFilter("Code", '<>10');
        Observer.Observe('ne-10', ListOf(Rec));
        Observer.Expect('or-9-10', '10,9,');
        Observer.Expect('or-10-0010', '0010,10,');
        Observer.Expect('range-or', 'A9,');
        Observer.Expect('wild-10', '10,1010999,109002,');
        Observer.Expect('wild-end-10', '0010,010,10,A10,');
        Observer.Expect('range-1-9', '10,1010999,109002,2,9,');
        Observer.Expect('gt9-and-lt109003', '');
        Observer.Expect('ne-10', '0010,010,1010999,109002,2,9,A10,A9,');
        Observer.Verify();
    end;
}
