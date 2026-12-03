// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (P93); the lead measures the facts on a local BC 29 and turns them into assertions.
// Facts: BigText.AddText with a position, GetSubText overloads, Length, TextPos
// BC versions: 29 (27 and 28 by CI)

codeunit 56321 "LT P93 BigText GetSubText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TrySub(Big: BigText; Pos: Integer; Len: Integer; WithLen: Boolean; var R: Text; var Ret: Integer)
    begin
        if WithLen then
            Ret := Big.GetSubText(R, Pos, Len)
        else
            Ret := Big.GetSubText(R, Pos);
    end;

    [TryFunction]
    local procedure TrySubBig(Big: BigText; Pos: Integer; Len: Integer; WithLen: Boolean; var R: Text; var Ret: Integer)
    var
        Target: BigText;
    begin
        if WithLen then
            Ret := Big.GetSubText(Target, Pos, Len)
        else
            Ret := Big.GetSubText(Target, Pos);
        if Target.Length() > 0 then
            Target.GetSubText(R, 1);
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

    local procedure Sub(Big: BigText; Pos: Integer; Len: Integer; WithLen: Boolean): Text
    var
        R: Text;
        Ret: Integer;
    begin
        R := 'unset';
        if TrySub(Big, Pos, Len, WithLen, R, Ret) then
            exit('ret=' + Format(Ret) + ' text=[' + R + ']');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure SubB(Big: BigText; Pos: Integer; Len: Integer; WithLen: Boolean): Text
    var
        R: Text;
        Ret: Integer;
    begin
        R := 'unset';
        if TrySubBig(Big, Pos, Len, WithLen, R, Ret) then
            exit('ret=' + Format(Ret) + ' text=[' + R + ']');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Mk(S: Text): BigText
    var
        Big: BigText;
    begin
        Big.AddText(S);
        exit(Big);
    end;

    [Test]
    procedure GetSubText_Text()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigText;
    begin
        Big.AddText('abcdef');
        Observer.Observe('all', Sub(Big, 1, 0, false));
        Observer.Observe('from3', Sub(Big, 3, 0, false));
        Observer.Observe('last', Sub(Big, 6, 0, false));
        Observer.Observe('len-mid', Sub(Big, 2, 3, true));
        Observer.Observe('len-exact', Sub(Big, 4, 3, true));
        Observer.Observe('len-too-long', Sub(Big, 4, 10, true));
        Observer.Observe('len-zero', Sub(Big, 2, 0, true));
        Observer.Observe('len-negative', Sub(Big, 2, -1, true));
        Observer.Observe('pos-after-end', Sub(Big, 7, 0, false));
        Observer.Observe('pos-after-end-len', Sub(Big, 7, 1, true));
        Observer.Observe('pos-far', Sub(Big, 100, 1, true));
        Observer.Observe('pos-zero', Sub(Big, 0, 0, false));
        Observer.Observe('pos-zero-len', Sub(Big, 0, 2, true));
        Observer.Observe('pos-negative', Sub(Big, -1, 2, true));
        Observer.Observe('len-1', Sub(Big, 1, 1, true));
        Observer.Observe('empty-big', Sub(Mk(''), 1, 0, false));
        Observer.Observe('empty-big-len', Sub(Mk(''), 1, 3, true));
        Observer.Expect('all', 'ret=6 text=[abcdef]');
        Observer.Expect('from3', 'ret=4 text=[cdef]');
        Observer.Expect('last', 'ret=1 text=[f]');
        Observer.Expect('len-mid', 'ret=3 text=[bcd]');
        Observer.Expect('len-exact', 'ret=3 text=[def]');
        Observer.Expect('len-too-long', 'ret=3 text=[def]');
        Observer.Expect('len-zero', 'ret=0 text=[]');
        Observer.Expect('len-negative', 'error:The value of COPYSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 0 to 2,147,483,647.|OutsidePermittedRange');
        Observer.Expect('pos-after-end', 'ret=0 text=[]');
        Observer.Expect('pos-after-end-len', 'ret=0 text=[]');
        Observer.Expect('pos-far', 'ret=0 text=[]');
        Observer.Expect('pos-zero', 'error:The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange');
        Observer.Expect('pos-zero-len', 'error:The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange');
        Observer.Expect('pos-negative', 'error:The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange');
        Observer.Expect('len-1', 'ret=1 text=[a]');
        Observer.Expect('empty-big', 'ret=0 text=[]');
        Observer.Expect('empty-big-len', 'ret=0 text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubText_Big()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigText;
    begin
        Big.AddText('abcdef');
        Observer.Observe('all', SubB(Big, 1, 0, false));
        Observer.Observe('from3', SubB(Big, 3, 0, false));
        Observer.Observe('len-mid', SubB(Big, 2, 3, true));
        Observer.Observe('len-too-long', SubB(Big, 4, 10, true));
        Observer.Observe('len-zero', SubB(Big, 2, 0, true));
        Observer.Observe('len-negative', SubB(Big, 2, -1, true));
        Observer.Observe('pos-after-end', SubB(Big, 7, 0, false));
        Observer.Observe('pos-far', SubB(Big, 100, 1, true));
        Observer.Observe('pos-zero', SubB(Big, 0, 0, false));
        Observer.Observe('pos-negative', SubB(Big, -1, 2, true));
        Observer.Observe('empty-big', SubB(Mk(''), 1, 0, false));
        Observer.Expect('all', 'ret=6 text=[abcdef]');
        Observer.Expect('from3', 'ret=4 text=[cdef]');
        Observer.Expect('len-mid', 'ret=3 text=[bcd]');
        Observer.Expect('len-too-long', 'ret=3 text=[def]');
        Observer.Expect('len-zero', 'ret=0 text=[unset]');
        Observer.Expect('len-negative', 'error:The value of COPYSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 0 to 2,147,483,647.|OutsidePermittedRange');
        Observer.Expect('pos-after-end', 'ret=0 text=[unset]');
        Observer.Expect('pos-far', 'ret=0 text=[unset]');
        Observer.Expect('pos-zero', 'error:The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange');
        Observer.Expect('pos-negative', 'error:The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2,147,483,647.|OutsidePermittedRange');
        Observer.Expect('empty-big', 'ret=0 text=[unset]');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubText_TargetOverwritten()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigText;
        Target: BigText;
        T: Text;
        Ret: Integer;
    begin
        Big.AddText('abcdef');
        Target.AddText('old-content');
        Ret := Big.GetSubText(Target, 2, 2);
        Observer.Observe('big-target-ret', Format(Ret));
        Observer.Observe('big-target-len', Format(Target.Length()));
        Observer.Observe('big-target', Content(Target));
        T := 'old';
        Ret := Big.GetSubText(T, 2, 2);
        Observer.Observe('text-target-ret', Format(Ret));
        Observer.Observe('text-target', T);
        T := 'old';
        Ret := Big.GetSubText(T, 4, 0);
        Observer.Observe('text-len0-ret', Format(Ret));
        Observer.Observe('text-len0', '[' + T + ']');
        Observer.Expect('big-target-ret', '2');
        Observer.Expect('big-target-len', '2');
        Observer.Expect('big-target', 'bc');
        Observer.Expect('text-target-ret', '2');
        Observer.Expect('text-target', 'bc');
        Observer.Expect('text-len0-ret', '0');
        Observer.Expect('text-len0', '[]');
        Observer.Verify();
    end;
}
