// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (P93); the lead measures the facts on a local BC 29 and turns them into assertions.
// Facts: BigText.AddText with a position, GetSubText overloads, Length, TextPos
// BC versions: 29 (27 and 28 by CI)

codeunit 70324 "LT P93 BigText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryAdd(var Big: BigText; S: Text; Pos: Integer)
    begin
        Big.AddText(S, Pos);
    end;

    [TryFunction]
    local procedure TryAddBig(var Big: BigText; Other: BigText; Pos: Integer)
    begin
        Big.AddText(Other, Pos);
    end;

    local procedure Content(Big: BigText): Text
    var
        T: Text;
    begin
        if Big.Length() = 0 then
            exit('');
        Big.GetSubText(T, 1);
        exit(T);
    end;

    local procedure Add(var Big: BigText; S: Text; Pos: Integer): Text
    begin
        if TryAdd(Big, S, Pos) then
            exit('ok len=' + Format(Big.Length()) + ' content=' + Content(Big));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode() + ' len=' + Format(Big.Length()));
    end;

    local procedure AddB(var Big: BigText; S: Text; Pos: Integer): Text
    var
        Other: BigText;
    begin
        Other.AddText(S);
        if TryAddBig(Big, Other, Pos) then
            exit('ok len=' + Format(Big.Length()) + ' content=' + Content(Big));
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode() + ' len=' + Format(Big.Length()));
    end;

    [Test]
    procedure AddText_Position_Text()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigText;
    begin
        Observer.Observe('start-empty', Add(Big, 'abc', 1));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('start', Add(Big, 'XY', 1));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('middle', Add(Big, 'XY', 3));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('end', Add(Big, 'XY', 7));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('last-char', Add(Big, 'XY', 6));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('beyond', Add(Big, 'XY', 9));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('far-beyond', Add(Big, 'XY', 1000));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('zero', Add(Big, 'XY', 0));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('negative', Add(Big, 'XY', -1));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('empty-text', Add(Big, '', 3));
        Clear(Big);
        Observer.Observe('empty-big-beyond', Add(Big, 'XY', 5));
        Clear(Big);
        Observer.Observe('empty-big-zero', Add(Big, 'XY', 0));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('repeat-1', Add(Big, 'XY', 3));
        Observer.Observe('repeat-2', Add(Big, 'Z', 3));
        Observer.Observe('repeat-end', Add(Big, 'E', Big.Length() + 1));
        Observer.Expect('start-empty', 'ok len=3 content=abc');
        Observer.Expect('start', 'ok len=8 content=XYabcdef');
        Observer.Expect('middle', 'ok len=8 content=abXYcdef');
        Observer.Expect('end', 'ok len=8 content=abcdefXY');
        Observer.Expect('last-char', 'ok len=8 content=abcdeXYf');
        Observer.Expect('beyond', 'ok len=8 content=abcdefXY');
        Observer.Expect('far-beyond', 'ok len=8 content=abcdefXY');
        Observer.Expect('zero', 'error:The value of INSSTR parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange len=6');
        Observer.Expect('negative', 'error:The value of INSSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange len=6');
        Observer.Expect('empty-text', 'ok len=6 content=abcdef');
        Observer.Expect('empty-big-beyond', 'ok len=2 content=XY');
        Observer.Expect('empty-big-zero', 'error:The value of INSSTR parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange len=0');
        Observer.Expect('repeat-1', 'ok len=8 content=abXYcdef');
        Observer.Expect('repeat-2', 'ok len=9 content=abZXYcdef');
        Observer.Expect('repeat-end', 'ok len=10 content=abZXYcdefE');
        Observer.Verify();
    end;

    [Test]
    procedure AddText_Position_Big()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigText;
    begin
        Observer.Observe('start-empty', AddB(Big, 'abc', 1));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('start', AddB(Big, 'XY', 1));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('middle', AddB(Big, 'XY', 3));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('end', AddB(Big, 'XY', 7));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('beyond', AddB(Big, 'XY', 9));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('zero', AddB(Big, 'XY', 0));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('negative', AddB(Big, 'XY', -1));
        Clear(Big);
        Big.AddText('abcdef');
        Observer.Observe('empty-other', AddB(Big, '', 3));
        Clear(Big);
        Big.AddText('abcdef');
        Big.AddText(Big, 4);
        Observer.Observe('self-middle', 'len=' + Format(Big.Length()) + ' content=' + Content(Big));
        Observer.Expect('start-empty', 'ok len=3 content=abc');
        Observer.Expect('start', 'ok len=8 content=XYabcdef');
        Observer.Expect('middle', 'ok len=8 content=abXYcdef');
        Observer.Expect('end', 'ok len=8 content=abcdefXY');
        Observer.Expect('beyond', 'ok len=8 content=abcdefXY');
        Observer.Expect('zero', 'error:The value of INSSTR parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange len=6');
        Observer.Expect('negative', 'error:The value of INSSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange len=6');
        Observer.Expect('empty-other', 'ok len=6 content=abcdef');
        Observer.Expect('self-middle', 'len=12 content=abcabcdefdef');
        Observer.Verify();
    end;

    [Test]
    procedure AddText_NoPosition()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigText;
        Other: BigText;
    begin
        Big.AddText('abc');
        Big.AddText('def');
        Observer.Observe('text-append', 'len=' + Format(Big.Length()) + ' content=' + Content(Big));
        Other.AddText('ghi');
        Big.AddText(Other);
        Observer.Observe('big-append', 'len=' + Format(Big.Length()) + ' content=' + Content(Big));
        Big.AddText('');
        Observer.Observe('empty-append', 'len=' + Format(Big.Length()));
        Big.AddText('jkl', 1);
        Observer.Observe('pos1', 'len=' + Format(Big.Length()) + ' content=' + Content(Big));
        Clear(Big);
        Observer.Observe('cleared-len', Format(Big.Length()));
        Big.AddText('ä€');
        Observer.Observe('unicode-len', Format(Big.Length()));
        Observer.Observe('unicode', Content(Big));
        Observer.Expect('text-append', 'len=6 content=abcdef');
        Observer.Expect('big-append', 'len=9 content=abcdefghi');
        Observer.Expect('empty-append', 'len=9');
        Observer.Expect('pos1', 'len=12 content=jklabcdefghi');
        Observer.Expect('cleared-len', '0');
        Observer.Expect('unicode-len', '2');
        Observer.Expect('unicode', 'ä€');
        Observer.Verify();
    end;
}
