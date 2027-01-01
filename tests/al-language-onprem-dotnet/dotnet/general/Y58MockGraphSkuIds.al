// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app
// Probe: cells beside codeunit 61455 (Y58MockGraphQuery.al) on the in-memory MockGraphQuery:
//   which SkuId AddDirectorySubscribedSku compares after a held SkuId changed; where a read SkuId goes besides a Text variable;
//   Guid into Text from AL and .NET collections; the error of a member on a null PrepaidUnits.
// Facts: the add raises when any held SkuInfo has the new SkuInfo's SkuId at the time of the add, whatever it had when it was
//   added. A Text or Code parameter checks its length against the 38 characters; a plain assignment to Text[10] or Code[10]
//   does not, and MaxStrLen of that Text[10] then answers 2048.
// Not measured: other .NET result types stored into a short variable; two mocks; a SkuId changed between GetEnumerator and Current.
// Expected values: local BC 28.5 container; the corpus CI run is the evidence for all versions.
// BC versions: 27, 28, 29
dotnet
{
    assembly("Microsoft.Dynamics.Nav.AzureADGraphClient")
    {
        type("Microsoft.Dynamics.Nav.AzureADGraphClient.MockGraphQuery"; LtY58IdMock) { }
    }
    assembly("Microsoft.Dynamics.Nav.LicensingService.Model")
    {
        type("Microsoft.Dynamics.Nav.LicensingService.Model.SkuInfo"; LtY58IdSku) { }
        type("Microsoft.Dynamics.Nav.LicensingService.Model.LicenseUnitsInfo"; LtY58IdUnits) { }
    }
    assembly("mscorlib")
    {
        type("System.Collections.ArrayList"; LtY58IdArrayList) { }
    }
}

codeunit 61430 "LT Y58 Sku Id Cells"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mock: DotNet LtY58IdMock;

    local procedure IdOf(Name: Text) Result: Guid
    begin
        case Name of
            'X':
                Evaluate(Result, '{aaaaaaaa-1111-4222-8333-bbbbbbbbbbbb}');
            'G':
                Evaluate(Result, '{cccccccc-4444-4555-8666-dddddddddddd}');
            'H':
                Evaluate(Result, '{eeeeeeee-7777-4888-8999-ffffffffffff}');
        end;
    end;

    local procedure NameOf(Id: Guid): Text
    begin
        if IsNullGuid(Id) then
            exit('empty');
        if Id = IdOf('X') then
            exit('X');
        if Id = IdOf('G') then
            exit('G');
        if Id = IdOf('H') then
            exit('H');
        exit('other');
    end;

    local procedure NewSku(var Sku: DotNet LtY58IdSku; IdName: Text; Part: Text)
    begin
        Sku := Sku.SkuInfo();
        if IdName <> '' then
            Sku.SkuId := IdOf(IdName);
        Sku.SkuPartNumber := Part;
    end;

    [TryFunction]
    local procedure TryAdd(Sku: DotNet LtY58IdSku)
    begin
        Mock.AddDirectorySubscribedSku(Sku);
    end;

    // "added" or the error, then the held SKUs as part:id
    local procedure Add(Sku: DotNet LtY58IdSku) Result: Text
    var
        Item: DotNet LtY58IdSku;
        Id: Guid;
    begin
        if TryAdd(Sku) then
            Result := 'added'
        else
            Result := GetLastErrorCode() + ' ' + Format(GetLastErrorText().EndsWith('SubscribedSku already exists.'));
        Result += ' |';
        foreach Item in Mock.GetDirectorySubscribedSkus() do begin
            Id := Item.SkuId;
            Result += ' ' + Format(Item.SkuPartNumber()) + ':' + NameOf(Id);
        end;
    end;

    [Test]
    procedure MockGraph_AddSku_HeldIdChanged_NewTakesChangedOrOldId()
    // CLAIM: after a held SkuId changed, a new SkuInfo with the changed id raises and one with the old id is added.
    var
        Observer: Codeunit "Probe Observer";
        A: DotNet LtY58IdSku;
        B: DotNet LtY58IdSku;
        C: DotNet LtY58IdSku;
    begin
        Mock := Mock.MockGraphQuery();
        NewSku(A, 'X', 'A');
        Add(A);
        A.SkuId := IdOf('G');
        NewSku(B, 'G', 'B');
        Observer.Observe('new takes changed id', Add(B));
        NewSku(C, 'X', 'C');
        Observer.Observe('new takes old id', Add(C));
        NewSku(B, 'G', 'B');
        Observer.Observe('changed id again', Add(B));
        Observer.Expect('new takes changed id', 'DotNetInvoke:Argument Yes | A:G');
        Observer.Expect('new takes old id', 'added | A:G C:X');
        Observer.Expect('changed id again', 'DotNetInvoke:Argument Yes | A:G C:X');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddSku_HeldEmptyIdChanged()
    // CLAIM: after a held empty SkuId changed, a second empty one is added, and the changed id then raises.
    var
        Observer: Codeunit "Probe Observer";
        A: DotNet LtY58IdSku;
        B: DotNet LtY58IdSku;
        C: DotNet LtY58IdSku;
    begin
        Mock := Mock.MockGraphQuery();
        NewSku(A, '', 'A');
        Add(A);
        A.SkuId := IdOf('G');
        NewSku(C, 'G', 'C');
        Observer.Observe('new takes changed id', Add(C));
        NewSku(B, '', 'B');
        Observer.Observe('new takes old empty id', Add(B));
        Observer.Expect('new takes changed id', 'DotNetInvoke:Argument Yes | A:G');
        Observer.Expect('new takes old empty id', 'added | A:G B:empty');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddSku_HeldIdSetBack()
    // CLAIM: a held SkuId that was changed and set back raises for that id, and the id it had in between is free.
    var
        Observer: Codeunit "Probe Observer";
        A: DotNet LtY58IdSku;
        B: DotNet LtY58IdSku;
        C: DotNet LtY58IdSku;
    begin
        Mock := Mock.MockGraphQuery();
        NewSku(A, 'X', 'A');
        Add(A);
        A.SkuId := IdOf('G');
        A.SkuId := IdOf('X');
        NewSku(B, 'X', 'B');
        Observer.Observe('set back id', Add(B));
        NewSku(C, 'G', 'C');
        Observer.Observe('id in between', Add(C));
        Observer.Expect('set back id', 'DotNetInvoke:Argument Yes | A:X');
        Observer.Expect('id in between', 'added | A:X C:G');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddSku_IdChangedThroughWalkedItem()
    // CLAIM: a SkuId set through the enumerated item counts like one set through the variable that was added.
    var
        Observer: Codeunit "Probe Observer";
        A: DotNet LtY58IdSku;
        B: DotNet LtY58IdSku;
        C: DotNet LtY58IdSku;
        Item: DotNet LtY58IdSku;
    begin
        Mock := Mock.MockGraphQuery();
        NewSku(A, 'X', 'A');
        Add(A);
        foreach Item in Mock.GetDirectorySubscribedSkus() do
            Item.SkuId := IdOf('G');
        NewSku(B, 'G', 'B');
        Observer.Observe('new takes changed id', Add(B));
        NewSku(C, 'X', 'C');
        Observer.Observe('new takes old id', Add(C));
        Observer.Expect('new takes changed id', 'DotNetInvoke:Argument Yes | A:G');
        Observer.Expect('new takes old id', 'added | A:G C:X');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddSku_SecondHeldChangedToTheFirstId()
    // CLAIM: two held SKUs can end up with one id; only the current ids decide the next adds.
    var
        Observer: Codeunit "Probe Observer";
        A: DotNet LtY58IdSku;
        B: DotNet LtY58IdSku;
        C: DotNet LtY58IdSku;
        D: DotNet LtY58IdSku;
    begin
        Mock := Mock.MockGraphQuery();
        NewSku(A, 'X', 'A');
        Add(A);
        NewSku(B, 'G', 'B');
        Add(B);
        B.SkuId := IdOf('X');
        NewSku(C, 'H', 'C');
        Observer.Observe('unrelated id', Add(C));
        NewSku(D, 'G', 'D');
        Observer.Observe('freed id', Add(D));
        Observer.Expect('unrelated id', 'added | A:X B:X C:H');
        Observer.Expect('freed id', 'added | A:X B:X C:H D:G');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_AddSku_SameInstanceAfterIdChange()
    // CLAIM: the same instance added again raises also after its SkuId changed or was set back.
    var
        Observer: Codeunit "Probe Observer";
        A: DotNet LtY58IdSku;
        B: DotNet LtY58IdSku;
    begin
        Mock := Mock.MockGraphQuery();
        NewSku(A, 'X', 'A');
        Add(A);
        A.SkuId := IdOf('G');
        Observer.Observe('changed', Add(A));
        Observer.Observe('changed, third add', Add(A));
        NewSku(B, 'X', 'B');
        Observer.Observe('old id of it', Add(B));
        A.SkuId := IdOf('H');
        A.SkuId := IdOf('G');
        Observer.Observe('set back', Add(A));
        Observer.Expect('changed', 'DotNetInvoke:Argument Yes | A:G');
        Observer.Expect('changed, third add', 'DotNetInvoke:Argument Yes | A:G');
        Observer.Expect('old id of it', 'added | A:G B:X');
        Observer.Expect('set back', 'DotNetInvoke:Argument Yes | A:G B:X');
        Observer.Verify();
    end;
}

codeunit 61431 "LT Y58 Sku Id Text Cells"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure NewSku(var Sku: DotNet LtY58IdSku)
    var
        Id: Guid;
    begin
        Evaluate(Id, '{abcdefab-cdef-4abc-8def-abcdefabcdef}');
        Sku := Sku.SkuInfo();
        Sku.SkuId := Id;
    end;

    local procedure Outcome(Ok: Boolean; Value: Text): Text
    begin
        if Ok then
            exit(Value);
        exit(GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    local procedure TakeText(Value: Text): Text
    begin
        exit(Value);
    end;

    local procedure TakeText50(Value: Text[50]): Text
    begin
        exit(Value);
    end;

    local procedure TakeText10(Value: Text[10]): Text
    begin
        exit(Value);
    end;

    local procedure TakeCode50(Value: Code[50]): Text
    begin
        exit(Value);
    end;

    local procedure TakeCode10(Value: Code[10]): Text
    begin
        exit(Value);
    end;

    local procedure TakeVariant(Value: Variant): Text
    begin
        exit(Format(Value.IsGuid()) + ' ' + Format(Value));
    end;

    local procedure ReturnText(Sku: DotNet LtY58IdSku): Text
    begin
        exit(Sku.SkuId);
    end;

    local procedure ReturnText50(Sku: DotNet LtY58IdSku): Text[50]
    begin
        exit(Sku.SkuId);
    end;

    local procedure ReturnCode50(Sku: DotNet LtY58IdSku): Code[50]
    begin
        exit(Sku.SkuId);
    end;

    local procedure ReturnNamed(Sku: DotNet LtY58IdSku) Result: Text
    begin
        Result := Sku.SkuId;
    end;

    [TryFunction]
    local procedure TryPassText10(Sku: DotNet LtY58IdSku; var Result: Text)
    begin
        Result := TakeText10(Sku.SkuId);
    end;

    [TryFunction]
    local procedure TryPassCode10(Sku: DotNet LtY58IdSku; var Result: Text)
    begin
        Result := TakeCode10(Sku.SkuId);
    end;

    [TryFunction]
    local procedure TryPassOnToText10(Source: Text; var Result: Text)
    var
        Target: Text[10];
    begin
        Target := Source;
        Result := Target;
    end;

    [Test]
    procedure MockGraph_SkuId_AsArgument()
    // CLAIM: a read SkuId reaches a Text or Code parameter as the braced upper-case text; a parameter of length 10 raises.
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58IdSku;
        Result: Text;
    begin
        NewSku(Sku);
        Observer.Observe('Text', TakeText(Sku.SkuId));
        Observer.Observe('Text[50]', TakeText50(Sku.SkuId));
        Observer.Observe('Code[50]', TakeCode50(Sku.SkuId));
        Observer.Observe('Variant', TakeVariant(Sku.SkuId));
        Observer.Observe('Text[10]', Outcome(TryPassText10(Sku, Result), Result));
        Observer.Observe('Code[10]', Outcome(TryPassCode10(Sku, Result), Result));
        Observer.Expect('Text', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Text[50]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Code[50]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Variant', 'Yes {ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Text[10]', 'StringLengthExceeded: The length of the string is 38, but it must be less than or equal to 10 characters. Value: {ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Code[10]', 'StringLengthExceeded: The length of the string is 38, but it must be less than or equal to 10 characters. Value: {ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_AsBuiltinArgument()
    // CLAIM: the text builtins see the 38 characters of the braced upper-case text.
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58IdSku;
    begin
        NewSku(Sku);
        Observer.Observe('StrLen', Format(StrLen(Sku.SkuId)));
        Observer.Observe('CopyStr 1 50', CopyStr(Sku.SkuId, 1, 50));
        Observer.Observe('CopyStr 2', CopyStr(Sku.SkuId, 2));
        Observer.Observe('UpperCase', UpperCase(Sku.SkuId));
        Observer.Observe('LowerCase', LowerCase(Sku.SkuId));
        Observer.Observe('DelChr', DelChr(Sku.SkuId, '=', '{}-'));
        Observer.Observe('StrSubstNo', StrSubstNo('%1', Sku.SkuId));
        Observer.Expect('StrLen', '38');
        Observer.Expect('CopyStr 1 50', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('CopyStr 2', 'ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('UpperCase', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('LowerCase', '{abcdefab-cdef-4abc-8def-abcdefabcdef}');
        Observer.Expect('DelChr', 'ABCDEFABCDEF4ABC8DEFABCDEFABCDEF');
        Observer.Expect('StrSubstNo', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_AsReturnValue()
    // CLAIM: a read SkuId returned from a Text or Code procedure is the braced upper-case text.
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58IdSku;
    begin
        NewSku(Sku);
        Observer.Observe('Text', ReturnText(Sku));
        Observer.Observe('Text[50]', ReturnText50(Sku));
        Observer.Observe('Code[50]', ReturnCode50(Sku));
        Observer.Observe('named', ReturnNamed(Sku));
        Observer.Expect('Text', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Text[50]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Code[50]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('named', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Verify();
    end;

    [Test]
    procedure MockGraph_SkuId_AssignedToLengthedVariable()
    // CLAIM: assigning a read SkuId to Text[10] or Code[10] does not check the length; the variable holds all 38 characters.
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58IdSku;
        Text50: Text[50];
        Code50: Code[50];
        Text10: Text[10];
        Copy10: Text[10];
        Code10: Code[10];
        Result: Text;
    begin
        NewSku(Sku);
        Text50 := Sku.SkuId;
        Code50 := Sku.SkuId;
        Text10 := Sku.SkuId;
        Code10 := Sku.SkuId;
        Observer.Observe('Text[50]', Text50);
        Observer.Observe('Code[50]', Code50);
        Observer.Observe('Text[10]', Text10);
        Observer.Observe('Code[10]', Code10);
        Observer.Observe('MaxStrLen of Text[10]', Format(MaxStrLen(Text10)));
        Copy10 := Text10;
        Observer.Observe('copied to a second Text[10]', Copy10);
        Observer.Observe('passed on to Text[10]', Outcome(TryPassOnToText10(Text10, Result), Result));
        Observer.Expect('Text[50]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Code[50]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Text[10]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('Code[10]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('MaxStrLen of Text[10]', '2048');
        Observer.Expect('copied to a second Text[10]', '{ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Expect('passed on to Text[10]', 'StringLengthExceeded: The length of the string is 38, but it must be less than or equal to 10 characters. Value: {ABCDEFAB-CDEF-4ABC-8DEF-ABCDEFABCDEF}');
        Observer.Verify();
    end;
}

codeunit 61432 "LT Y58 Sku Guid And Units"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure OtherId() Result: Guid
    begin
        Evaluate(Result, '{fedcbafe-dcba-4fed-9cba-fedcbafedcba}');
    end;

    local procedure ReadSkuId()
    var
        Sku: DotNet LtY58IdSku;
        Id: Text;
    begin
        Sku := Sku.SkuInfo();
        Id := Sku.SkuId;
    end;

    [TryFunction]
    local procedure TryForeachArrayList(var Result: Text)
    var
        Values: DotNet LtY58IdArrayList;
        Item: Text;
    begin
        Values := Values.ArrayList();
        Values.Add(OtherId());
        foreach Item in Values do
            Result += Item;
    end;

    [TryFunction]
    local procedure TryArrayListItem(var Result: Text)
    var
        Values: DotNet LtY58IdArrayList;
    begin
        Values := Values.ArrayList();
        Values.Add(OtherId());
        Result := Values.Item(0);
    end;

    local procedure Outcome(Ok: Boolean; Value: Text): Text
    begin
        if Ok then
            exit(Value);
        exit(GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [Test]
    procedure MockGraph_GuidIntoText_AfterSkuIdRead()
    // CLAIM: after a SkuId was read, a Guid from AL reaches a Text braced; a Guid from an ArrayList cannot be evaluated into Text.
    // On 27 the foreach over the ArrayList raises an invalid conversion from Guid to NavText instead.
    var
        Observer: Codeunit "Probe Observer";
        Guids: List of [Guid];
        Held: Variant;
        Item: Text;
        Result: Text;
    begin
        Guids.Add(OtherId());
        ReadSkuId();
        foreach Item in Guids do
            Observer.Observe('foreach List', Item);
        ReadSkuId();
        Item := Guids.Get(1);
        Observer.Observe('List.Get', Item);
        ReadSkuId();
        Item := OtherId();
        Observer.Observe('Guid', Item);
        ReadSkuId();
        Held := OtherId();
        Item := Held;
        Observer.Observe('Variant', Item);
        ReadSkuId();
        Observer.Observe('foreach ArrayList', Outcome(TryForeachArrayList(Result), Result));
        ReadSkuId();
        Observer.Observe('ArrayList.Item', Outcome(TryArrayListItem(Result), Result));
        Observer.Expect('foreach List', '{FEDCBAFE-DCBA-4FED-9CBA-FEDCBAFEDCBA}');
        Observer.Expect('List.Get', '{FEDCBAFE-DCBA-4FED-9CBA-FEDCBAFEDCBA}');
        Observer.Expect('Guid', '{FEDCBAFE-DCBA-4FED-9CBA-FEDCBAFEDCBA}');
        Observer.Expect('Variant', '{FEDCBAFE-DCBA-4FED-9CBA-FEDCBAFEDCBA}');
#if BC28PLUS
        Observer.Expect('foreach ArrayList', 'Evaluate:Argument: The value "fedcbafe-dcba-4fed-9cba-fedcbafedcba" can''t be evaluated into type Text.');
#else
        Observer.Expect('foreach ArrayList', 'Argument: Invalid Conversion. Source: Guid, Destination: NavText.');
#endif
        Observer.Expect('ArrayList.Item', 'Evaluate:Argument: The value "fedcbafe-dcba-4fed-9cba-fedcbafedcba" can''t be evaluated into type Text.');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryEnabled(Sku: DotNet LtY58IdSku)
    var
        Value: Integer;
    begin
        Value := Sku.PrepaidUnits().Enabled();
    end;

    [TryFunction]
    local procedure TrySuspended(Sku: DotNet LtY58IdSku)
    var
        Value: Integer;
    begin
        Value := Sku.PrepaidUnits().Suspended();
    end;

    [TryFunction]
    local procedure TryWarning(Sku: DotNet LtY58IdSku)
    var
        Value: Integer;
    begin
        Value := Sku.PrepaidUnits().Warning();
    end;

    [TryFunction]
    local procedure TrySetEnabled(Sku: DotNet LtY58IdSku)
    begin
        Sku.PrepaidUnits().Enabled := 1;
    end;

    [TryFunction]
    local procedure TryEnabledOfVariable(Sku: DotNet LtY58IdSku)
    var
        Units: DotNet LtY58IdUnits;
        Value: Integer;
    begin
        Units := Sku.PrepaidUnits();
        Value := Units.Enabled();
    end;

    local procedure Raised(Ok: Boolean): Text
    begin
        if Ok then
            exit('no error');
        exit(GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [Test]
    procedure MockGraph_NullPrepaidUnits_ErrorTexts()
    // CLAIM: a member on the null PrepaidUnits of a chain raises with the member name alone; through a variable with the type name.
    var
        Observer: Codeunit "Probe Observer";
        Sku: DotNet LtY58IdSku;
        Start: Text;
    begin
        Sku := Sku.SkuInfo();
        Observer.Observe('chain Enabled', Raised(TryEnabled(Sku)));
        Observer.Observe('chain Suspended', Raised(TrySuspended(Sku)));
        Observer.Observe('chain Warning', Raised(TryWarning(Sku)));
        Observer.Observe('chain set Enabled', Raised(TrySetEnabled(Sku)));
        Observer.Observe('variable Enabled', Raised(TryEnabledOfVariable(Sku)));
        Start := 'DotNetVariableNotCreated: A DotNet variable has not been instantiated. Attempting to call ';
        Observer.Expect('chain Enabled', Start + 'Enabled in CodeUnit LT Y58 Sku Guid And Units: TryEnabled');
        Observer.Expect('chain Suspended', Start + 'Suspended in CodeUnit LT Y58 Sku Guid And Units: TrySuspended');
        Observer.Expect('chain Warning', Start + 'Warning in CodeUnit LT Y58 Sku Guid And Units: TryWarning');
        Observer.Expect('chain set Enabled', Start + 'Enabled in CodeUnit LT Y58 Sku Guid And Units: TrySetEnabled');
        Observer.Expect('variable Enabled', Start + 'Microsoft.Dynamics.Nav.LicensingService.Model.LicenseUnitsInfo.Enabled in CodeUnit LT Y58 Sku Guid And Units: TryEnabledOfVariable');
        Observer.Verify();
    end;
}
