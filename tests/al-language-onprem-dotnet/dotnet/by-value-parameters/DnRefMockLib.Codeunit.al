// local object: the parameter shapes of this object are what the test checks
codeunit 99152 "DN Ref Mock Lib"
{
    procedure Make(var V: DotNet DnRefMockGraph; Tag: Text)
    begin
        V := V.MockGraphQuery();
        AddUser(V, Tag);
    end;

    procedure Desc(V: DotNet DnRefMockGraph): Text
    var
        R: Text;
        Tag: Text;
    begin
        if IsNull(V) then
            exit('null');
        R := 'mock[';
        foreach Tag in Tags() do
            if Has(V, Tag) then
                R += Tag;
        exit(R + ']');
    end;

    procedure AddUser(Target: DotNet DnRefMockGraph; Tag: Text)
    var
        U: DotNet DnRefUserInfo;
    begin
        U := U.UserInfo();
        U.ObjectId := Tag;
        Target.AddUser(U);
    end;

    local procedure Tags() L: List of [Text]
    begin
        L.Add('A');
        L.Add('B');
        L.Add('C');
        L.Add('+');
    end;

    [TryFunction]
    local procedure Has(V: DotNet DnRefMockGraph; Tag: Text)
    var
        U: DotNet DnRefUserInfo;
    begin
        U := V.GetUserByObjectId(Tag);
    end;
}
