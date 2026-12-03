// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-gettable-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), table "Probe Ref Row" (51884)
// Probe: written against BC 29 for al-runner issue 8991. A RecordRef handed on through `var` parameters (procedures and an event
// with a `var` RecordRef parameter) and then given a Record by GetTable. Which variables see the row: the caller of the `var`
// chain, an assigned alias of the caller's RecordRef (GetTableUpdatesAnAssignedAliasOfTheSameTable in
// TestRecordRefGetTableAlias.al measures the alias without a `var` call), and a RecordRef the callee assigned to the `var`
// parameter. Each cell has a control without the `var` call that differs in that one fact.
// BC versions: 27.5+ (observed on local BC 27.5, 28.5 and 29.0: every cell the same)

codeunit 51886 "REC RecRef VarWriteBack Tests"
{
    Subtype = Test;
    EventSubscriberInstance = Manual;
    TestPermissions = Disabled;

    [Test]
    procedure VarChainEventGetTableFilteredSeenByCaller()
    var
        Row: Record "Probe Ref Row";
        Ref: RecordRef;
        Handler: Codeunit "REC RecRef VarWriteBack Tests";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.SetFilter(Id, '1|2');
        Ref.GetTable(Row);
        BindSubscription(Handler);
        OuterVar(Ref);
        UnbindSubscription(Handler);
        Observer.Observe('caller.id', Format(Ref.Field(1).Value));
        Observer.Observe('caller.category', Format(Ref.Field(2).Value));
        Observer.Observe('caller.filters', Ref.GetFilters());
        Observer.Observe('caller.count', Format(Ref.Count()));
        Observer.Expect('caller.id', '1');
        Observer.Expect('caller.category', '7');
        Observer.Expect('caller.filters', 'Id: 2');
        Observer.Expect('caller.count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure VarChainEventGetTableUnfilteredSeenByCaller()
    var
        Row: Record "Probe Ref Row";
        Ref: RecordRef;
        Handler: Codeunit "REC RecRef VarWriteBack Tests";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Ref.GetTable(Row);
        BindSubscription(Handler);
        OuterVar(Ref);
        UnbindSubscription(Handler);
        Observer.Observe('caller.id', Format(Ref.Field(1).Value));
        Observer.Observe('caller.category', Format(Ref.Field(2).Value));
        Observer.Observe('caller.filters', Ref.GetFilters());
        Observer.Expect('caller.id', '1');
        Observer.Expect('caller.category', '7');
        Observer.Expect('caller.filters', 'Id: 2');
        Observer.Verify();
    end;

    [Test]
    procedure VarChainEventGetTableAssignedAliasOfCaller()
    var
        Row: Record "Probe Ref Row";
        Ref: RecordRef;
        Alias: RecordRef;
        Handler: Codeunit "REC RecRef VarWriteBack Tests";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.Id := 1;
        Ref.GetTable(Row);
        Alias := Ref;
        BindSubscription(Handler);
        OuterVar(Ref);
        UnbindSubscription(Handler);
        Observer.Observe('caller.category', Format(Ref.Field(2).Value));
        Observer.Observe('alias.category', Format(Alias.Field(2).Value));
        Observer.Expect('caller.category', '7');
        Observer.Expect('alias.category', '7');
        Observer.Verify();
    end;

    [Test]
    procedure SourceGetTableAssignedAliasNoVarControl()
    var
        Row: Record "Probe Ref Row";
        Ref: RecordRef;
        Alias: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.Id := 1;
        Ref.GetTable(Row);
        Alias := Ref;
        Row.Category := 7;
        Ref.GetTable(Row);
        Observer.Observe('caller.category', Format(Ref.Field(2).Value));
        Observer.Observe('alias.category', Format(Alias.Field(2).Value));
        Observer.Expect('caller.category', '7');
        Observer.Expect('alias.category', '7');
        Observer.Verify();
    end;

    [Test]
    procedure AliasGetTableInVarCalleeAfterInnerVarCall()
    var
        Row: Record "Probe Ref Row";
        Original: RecordRef;
        Alias: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.Id := 1;
        Original.GetTable(Row);
        Alias := Original;
        GetTableAfterInnerCall(Alias);
        Observer.Observe('original.category', Format(Original.Field(2).Value));
        Observer.Observe('alias.category', Format(Alias.Field(2).Value));
        Observer.Expect('original.category', '7');
        Observer.Expect('alias.category', '7');
        Observer.Verify();
    end;

    [Test]
    procedure AliasGetTableInVarCalleeNoInnerCallControl()
    var
        Row: Record "Probe Ref Row";
        Original: RecordRef;
        Alias: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.Id := 1;
        Original.GetTable(Row);
        Alias := Original;
        GetTableDirect(Alias);
        Observer.Observe('original.category', Format(Original.Field(2).Value));
        Observer.Observe('alias.category', Format(Alias.Field(2).Value));
        Observer.Expect('original.category', '7');
        Observer.Expect('alias.category', '7');
        Observer.Verify();
    end;

    [Test]
    procedure VarCalleeAssignsThenCallerGetTable()
    var
        Row: Record "Probe Ref Row";
        Other: RecordRef;
        Ref: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.Id := 1;
        Other.GetTable(Row);
        AssignFrom(Ref, Other);
        Row.Category := 7;
        Ref.GetTable(Row);
        Observer.Observe('other.category', Format(Other.Field(2).Value));
        Observer.Observe('ref.category', Format(Ref.Field(2).Value));
        Observer.Expect('other.category', '7');
        Observer.Expect('ref.category', '7');
        Observer.Verify();
    end;

    [Test]
    procedure VarEventGetTableAssignedAlias()
    var
        Row: Record "Probe Ref Row";
        Original: RecordRef;
        Alias: RecordRef;
        Handler: Codeunit "REC RecRef VarWriteBack Tests";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.Id := 1;
        Original.GetTable(Row);
        Alias := Original;
        BindSubscription(Handler);
        OnVarReplacePlain(Alias);
        UnbindSubscription(Handler);
        Observer.Observe('original.category', Format(Original.Field(2).Value));
        Observer.Observe('alias.category', Format(Alias.Field(2).Value));
        Observer.Expect('original.category', '7');
        Observer.Expect('alias.category', '7');
        Observer.Verify();
    end;

    [Test]
    procedure OriginalHandedBackThenAliasGetTable()
    var
        Row: Record "Probe Ref Row";
        Original: RecordRef;
        Alias: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Row.Id := 1;
        Original.GetTable(Row);
        Alias := Original;
        Touch(Original);
        Row.Id := 1;
        Row.Category := 7;
        Alias.GetTable(Row);
        Observer.Observe('original.category', Format(Original.Field(2).Value));
        Observer.Observe('alias.category', Format(Alias.Field(2).Value));
        Observer.Expect('original.category', '7');
        Observer.Expect('alias.category', '7');
        Observer.Verify();
    end;

    local procedure OuterVar(var Ref: RecordRef)
    begin
        Touch(Ref);
        OnVarReplace(Ref);
    end;

    local procedure Touch(var Ref: RecordRef)
    begin
        if Ref.FindSet() then;
    end;

    local procedure GetTableAfterInnerCall(var Ref: RecordRef)
    var
        Row: Record "Probe Ref Row";
    begin
        Touch(Ref);
        Row.Id := 1;
        Row.Category := 7;
        Ref.GetTable(Row);
    end;

    local procedure GetTableDirect(var Ref: RecordRef)
    var
        Row: Record "Probe Ref Row";
    begin
        Row.Id := 1;
        Row.Category := 7;
        Ref.GetTable(Row);
    end;

    local procedure AssignFrom(var Ref: RecordRef; var Other: RecordRef)
    begin
        Ref := Other;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnVarReplace(var Ref: RecordRef)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnVarReplacePlain(var Ref: RecordRef)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC RecRef VarWriteBack Tests", 'OnVarReplace', '', false, false)]
    local procedure ReplaceVar(var Ref: RecordRef)
    var
        Input: Record "Probe Ref Row";
    begin
        Ref.SetTable(Input);
        Input.Category := 7;
        Input.SetRange(Id, 2);
        Ref.GetTable(Input);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC RecRef VarWriteBack Tests", 'OnVarReplacePlain', '', false, false)]
    local procedure ReplaceVarPlain(var Ref: RecordRef)
    var
        Input: Record "Probe Ref Row";
    begin
        Input.Id := 1;
        Input.Category := 7;
        Ref.GetTable(Input);
    end;

    local procedure Initialize()
    var
        Row: Record "Probe Ref Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Category := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Category := 2;
        Row.Insert();
    end;
}
