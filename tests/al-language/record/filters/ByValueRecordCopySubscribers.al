// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// local object: each object is under test (the record is passed by value by and to these objects, events and publishers)
// Fixtures used: none; objects 79700 (report, page), 79703..79706 (tables), 79710..79727 (codeunits)
// The subscribers of ByValueRecordCopy.al.

codeunit 79722 "BVRC Sub A"
{
    var
        Log: Codeunit "BVRC Log";
        Turn: Codeunit "BVRC Turn";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnStored', '', false, false)]
    local procedure HStored(Got: Record "BVRC Row")
    begin
        Log.Add('s1', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnTemp', '', false, false)]
    local procedure HTemp(Got: Record "BVRC Row" temporary)
    begin
        Log.Add('s1', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnDeclaredTemp', '', false, false)]
    local procedure HDeclaredTemp(Got: Record "BVRC Row" temporary)
    begin
        Log.Add('ds1', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVarStored', '', false, false)]
    local procedure HVarStored(Got: Record "BVRC Row")
    begin
        Log.Add('vs1', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVarTemp', '', false, false)]
    local procedure HVarTemp(Got: Record "BVRC Row" temporary)
    begin
        Log.Add('vs1', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnBuffer', '', false, false)]
    local procedure HBuffer(Got: Record "BVRC Buffer")
    begin
        Log.Add('s1', Log.DescribeBuffer(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnMode', '', false, false)]
    local procedure HMode(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Turn.Take(Given, Got);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnModeTemp', '', false, false)]
    local procedure HModeTemp(var Given: Record "BVRC Row"; Got: Record "BVRC Row" temporary)
    begin
        Turn.Take(Given, Got);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVariant', '', false, false)]
    local procedure HVariant(var Given: Record "BVRC Row"; Got: Variant)
    begin
        Turn.TakeVariant(Given, Got);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnArray', '', false, false)]
    local procedure HArray(var Given: array[2] of Record "BVRC Row"; Got: array[2] of Record "BVRC Row")
    begin
        Log.Raw('got=' + Got[1].Txt + '/' + Got[2].Txt);
        Given[1].Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnIntArray', '', false, false)]
    local procedure HIntArray(var Given: array[2] of Integer; Got: array[2] of Integer)
    begin
        Log.Raw('got=' + Format(Got[1]) + '/' + Format(Got[2]));
        Given[1] += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnInt', '', false, false)]
    local procedure HInt(var Given: Integer; Got: Integer)
    begin
        Log.Raw('got=' + Format(Got));
        Given += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnText', '', false, false)]
    local procedure HText(var Given: Text; Got: Text)
    begin
        Log.Raw('got=' + Got);
        Given += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnIntVariant', '', false, false)]
    local procedure HIntVariant(var Given: Integer; Got: Variant)
    begin
        Log.Raw('got=' + Format(Got));
        Given += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnGotOnly', '', false, false)]
    local procedure HGotOnly(Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Log.HoldTxt(Log.HeldTxt() + '+');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnOwnCopy', '', false, false)]
    local procedure HOwnCopy(Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Got.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Sender", 'OnSender', '', false, false)]
    local procedure HSender(var sender: Codeunit "BVRC Sender"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        sender.SetTxt(sender.GetTxt() + '+');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPair', '', false, false)]
    local procedure HPair(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairBusiness', '', false, false)]
    local procedure HPairBusiness(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairInternal', '', false, false)]
    local procedure HPairInternal(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairIsolated', '', false, false)]
    local procedure HPairIsolated(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairTemp', '', false, false)]
    local procedure HPairTemp(var Given: Record "BVRC Row"; Got: Record "BVRC Row" temporary)
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRC Row", 'OnTab', '', false, false)]
    local procedure HTab(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRC Report", 'OnRep', '', false, false)]
    local procedure HRep(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRC Page", 'OnPag', '', false, false)]
    local procedure HPag(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVarPublisher', '', false, false)]
    local procedure HVarPublisher(Given: Record "BVRC Row")
    begin
        Log.Raw('got=' + Given.Txt);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRC Row", OnAfterModifyEvent, '', false, false)]
    local procedure HModify(Rec: Record "BVRC Row"; RunTrigger: Boolean)
    begin
        Log.Raw('got=' + Rec.Txt);
    end;
}

codeunit 79723 "BVRC Sub B"
{
    var
        Log: Codeunit "BVRC Log";
        Turn: Codeunit "BVRC Turn";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnStored', '', false, false)]
    local procedure HStored(Got: Record "BVRC Row")
    begin
        Log.Add('s2', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnTemp', '', false, false)]
    local procedure HTemp(Got: Record "BVRC Row" temporary)
    begin
        Log.Add('s2', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnDeclaredTemp', '', false, false)]
    local procedure HDeclaredTemp(Got: Record "BVRC Row" temporary)
    begin
        Log.Add('ds2', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVarStored', '', false, false)]
    local procedure HVarStored(Got: Record "BVRC Row")
    begin
        Log.Add('vs2', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVarTemp', '', false, false)]
    local procedure HVarTemp(Got: Record "BVRC Row" temporary)
    begin
        Log.Add('vs2', Log.Describe(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnBuffer', '', false, false)]
    local procedure HBuffer(Got: Record "BVRC Buffer")
    begin
        Log.Add('s2', Log.DescribeBuffer(Got));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnMode', '', false, false)]
    local procedure HMode(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Turn.Take(Given, Got);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnModeTemp', '', false, false)]
    local procedure HModeTemp(var Given: Record "BVRC Row"; Got: Record "BVRC Row" temporary)
    begin
        Turn.Take(Given, Got);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVariant', '', false, false)]
    local procedure HVariant(var Given: Record "BVRC Row"; Got: Variant)
    begin
        Turn.TakeVariant(Given, Got);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnArray', '', false, false)]
    local procedure HArray(var Given: array[2] of Record "BVRC Row"; Got: array[2] of Record "BVRC Row")
    begin
        Log.Raw('got=' + Got[1].Txt + '/' + Got[2].Txt);
        Given[1].Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnIntArray', '', false, false)]
    local procedure HIntArray(var Given: array[2] of Integer; Got: array[2] of Integer)
    begin
        Log.Raw('got=' + Format(Got[1]) + '/' + Format(Got[2]));
        Given[1] += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnInt', '', false, false)]
    local procedure HInt(var Given: Integer; Got: Integer)
    begin
        Log.Raw('got=' + Format(Got));
        Given += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnText', '', false, false)]
    local procedure HText(var Given: Text; Got: Text)
    begin
        Log.Raw('got=' + Got);
        Given += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnIntVariant', '', false, false)]
    local procedure HIntVariant(var Given: Integer; Got: Variant)
    begin
        Log.Raw('got=' + Format(Got));
        Given += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnGotOnly', '', false, false)]
    local procedure HGotOnly(Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Log.HoldTxt(Log.HeldTxt() + '+');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnOwnCopy', '', false, false)]
    local procedure HOwnCopy(Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Got.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Sender", 'OnSender', '', false, false)]
    local procedure HSender(var sender: Codeunit "BVRC Sender"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        sender.SetTxt(sender.GetTxt() + '+');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPair', '', false, false)]
    local procedure HPair(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairBusiness', '', false, false)]
    local procedure HPairBusiness(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairInternal', '', false, false)]
    local procedure HPairInternal(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairIsolated', '', false, false)]
    local procedure HPairIsolated(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairTemp', '', false, false)]
    local procedure HPairTemp(var Given: Record "BVRC Row"; Got: Record "BVRC Row" temporary)
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRC Row", 'OnTab', '', false, false)]
    local procedure HTab(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRC Report", 'OnRep', '', false, false)]
    local procedure HRep(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRC Page", 'OnPag', '', false, false)]
    local procedure HPag(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVarPublisher', '', false, false)]
    local procedure HVarPublisher(var Given: Record "BVRC Row")
    begin
        Given.Txt += '+';
        Log.Raw('write');
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRC Row", OnAfterModifyEvent, '', false, false)]
    local procedure HModify(var Rec: Record "BVRC Row"; RunTrigger: Boolean)
    begin
        Rec.Txt += '+';
        Log.Raw('write');
    end;
}

codeunit 79724 "BVRC Sub C"
{
    var
        Log: Codeunit "BVRC Log";
        Turn: Codeunit "BVRC Turn";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPair', '', false, false)]
    local procedure HPair(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairBusiness', '', false, false)]
    local procedure HPairBusiness(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairInternal', '', false, false)]
    local procedure HPairInternal(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairIsolated', '', false, false)]
    local procedure HPairIsolated(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairTemp', '', false, false)]
    local procedure HPairTemp(var Given: Record "BVRC Row"; Got: Record "BVRC Row" temporary)
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRC Row", 'OnTab', '', false, false)]
    local procedure HTab(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRC Report", 'OnRep', '', false, false)]
    local procedure HRep(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRC Page", 'OnPag', '', false, false)]
    local procedure HPag(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnVarPublisher', '', false, false)]
    local procedure HVarPublisher(Given: Record "BVRC Row")
    begin
        Log.Raw('got=' + Given.Txt);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRC Row", OnAfterModifyEvent, '', false, false)]
    local procedure HModify(Rec: Record "BVRC Row"; RunTrigger: Boolean)
    begin
        Log.Raw('got=' + Rec.Txt);
    end;
}

codeunit 79725 "BVRC Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "BVRC Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRC Events", 'OnPairManual', '', false, false)]
    local procedure HPairManual(var Given: Record "BVRC Row"; Got: Record "BVRC Row")
    begin
        Log.Raw('got=' + Got.Txt);
        Given.Txt += '+';
    end;
}

codeunit 79726 "BVRC Turn"
{
    var
        Log: Codeunit "BVRC Log";

    // The first turn changes the caller's record through the var parameter; each turn reads its by-value record.
    procedure Take(var Given: Record "BVRC Row"; var Got: Record "BVRC Row")
    begin
        if StrPos(Log.All(), 'one') = 0 then begin
            Log.Raw('one ' + Log.Describe(Got));
            Change(Given);
        end else
            Log.Raw('two ' + Log.Describe(Got));
    end;

    procedure TakeVariant(var Given: Record "BVRC Row"; Got: Variant)
    var
        R: Record "BVRC Row";
    begin
        R := Got;
        Log.Raw('got=' + R.Txt);
        Given.Txt += '+';
    end;

    local procedure Change(var Given: Record "BVRC Row")
    var
        Other: Record "BVRC Row";
        Company: Record Company;
    begin
        case Log.GetMode() of
            1:
                Given.Get(2);
            2:
                Clear(Given);
            3:
                begin
                    Other.Id := 9;
                    Other.Txt := 'other';
                    Given := Other;
                end;
            4:
                begin
                    Given.SetLoadFields(Qty);
                    Given.Get(2);
                end;
            5:
                begin
                    Given.SetAutoCalcFields(Total);
                    Given.Get(2);
                end;
            6:
                begin
                    Given.SetRange(Qty, 20);
                    Given.FilterGroup(2);
                    Given.SetRange(Id, 2);
                    Given.SetCurrentKey(Qty);
                    Given.Ascending(false);
                end;
            7:
                Given.ReadIsolation := IsolationLevel::UpdLock;
            8:
                begin
                    Company.SetFilter(Name, '<>%1', CompanyName());
                    Company.FindFirst();
                    Given.ChangeCompany(Company.Name);
                end;
            9:
                begin
                    Given.Mark(true);
                    Given.MarkedOnly(true);
                end;
            10:
                Given.TransferFields(Other);
            11:
                Given.Init();
            12:
                Given.CalcFields(Total);
            13:
                Given.Reset();
        end;
    end;
}
