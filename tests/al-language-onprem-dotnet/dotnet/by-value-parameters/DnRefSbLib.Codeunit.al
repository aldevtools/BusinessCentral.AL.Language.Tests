// local object: the parameter shapes of this object are what the test checks
codeunit 99140 "DN Ref Sb Lib"
{
    procedure Make(var V: DotNet DnRefStringBuilder; Tag: Text)
    begin
        V := V.StringBuilder(Tag);
    end;

    procedure Desc(V: DotNet DnRefStringBuilder): Text
    begin
        if IsNull(V) then
            exit('null');
        exit('sb[' + V.ToString() + ']');
    end;
}
