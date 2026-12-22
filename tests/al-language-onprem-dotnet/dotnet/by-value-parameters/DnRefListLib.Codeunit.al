// local object: the parameter shapes of this object are what the test checks
codeunit 99146 "DN Ref List Lib"
{
    procedure Make(var V: DotNet DnRefList; Tag: Text)
    begin
        V := V.List();
        V.Add(Tag);
    end;

    procedure Desc(V: DotNet DnRefList): Text
    var
        R: Text;
        I: Integer;
    begin
        if IsNull(V) then
            exit('null');
        R := 'list[';
        for I := 0 to V.Count() - 1 do
            R += Format(V.Item(I));
        exit(R + ']');
    end;
}
