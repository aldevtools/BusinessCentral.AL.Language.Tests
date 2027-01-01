// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-truncate-method
// Scope: in-scope
// Fixtures used: TestRecordTruncateRefusalsObjects.al
// local object: each table has a definition of its own (event subscriber, Media, MediaSet, FlowField) and the tests commit
// BC versions: 27+
//
// What a refused Truncate() does, by reason of the refusal: the returned value when the result is
// used, the error of the statement form, the error text and code, and the rows left.
// Measured on BC 28.5 (al-runner 12332).
//
// Pinned elsewhere and not repeated here: the statement form for a static OnBeforeDelete
// subscriber, a filter on a FlowField, a Media or MediaSet field and a temporary record; a
// statement in a used TryFunction on a table with no other reason.
//
// Not measured: a FlowField filter with OnDatabaseDelete on; a denied permission together with a
// refusal; a virtual table inside a TryFunction.

codeunit 72196 "LT TRF Subscriber Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SubscribedErr: Label 'Truncate is not supported when the OnBeforeDelete and/or OnAfterDelete event is subscribed. Please remove the events subscriptions or use DeleteAll.', Locked = true;

    local procedure AssertRefused()
    begin
        Assert.AreEqual(SubscribedErr, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure ManualBefore_NotBound_Used()
    var
        Row: Record "LT TRF Before";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure ManualBefore_NotBound_Statement()
    var
        Row: Record "LT TRF Before";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        asserterror Row.Truncate();
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure ManualAfter_NotBound_Used()
    var
        Row: Record "LT TRF After";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure ManualAfter_NotBound_Statement()
    var
        Row: Record "LT TRF After";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        asserterror Row.Truncate();
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure ManualBefore_Bound_Used()
    var
        Row: Record "LT TRF Before";
        Subscriber: Codeunit "LT TRF Sub Before";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        BindSubscription(Subscriber);
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure ManualAfter_Bound_Statement()
    var
        Row: Record "LT TRF After";
        Subscriber: Codeunit "LT TRF Sub After";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        BindSubscription(Subscriber);
        asserterror Row.Truncate();
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure Static_Used()
    var
        Row: Record "LT TRF Static";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure Static_Statement_ErrorCode()
    var
        Row: Record "LT TRF Static";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        asserterror Row.Truncate();
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure ManualAfter_EmptyTable_Used()
    var
        Row: Record "LT TRF After";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefused();
        Assert.AreEqual(0, Row.Count(), 'rows left');
    end;

    [Test]
    procedure RecordRef_Used()
    var
        Row: Record "LT TRF After";
        Ref: RecordRef;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Ref.Open(Database::"LT TRF After");
        ClearLastError();
        Ok := Ref.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure RecordRef_Statement()
    var
        Row: Record "LT TRF After";
        Ref: RecordRef;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        Ref.Open(Database::"LT TRF After");
        asserterror Ref.Truncate();
        AssertRefused();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;
}

codeunit 72197 "LT TRF Media Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        MediaErr: Label 'Truncate is not supported when the field has Media and/or MediaSet fields.', Locked = true;
        SubscribedErr: Label 'Truncate is not supported when the OnBeforeDelete and/or OnAfterDelete event is subscribed. Please remove the events subscriptions or use DeleteAll.', Locked = true;

    local procedure AssertRefused(Ok: Boolean; ExpectedText: Text; Rows: Integer)
    begin
        Assert.IsFalse(Ok, 'result');
        Assert.AreEqual(ExpectedText, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
        Assert.AreEqual(1, Rows, 'rows left');
    end;

    [Test]
    procedure MediaSetField_Used()
    var
        Row: Record "LT TRF MediaSet";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        AssertRefused(Ok, MediaErr, Row.Count());
    end;

    [Test]
    procedure MediaField_Used()
    var
        Row: Record "LT TRF Media";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        AssertRefused(Ok, MediaErr, Row.Count());
    end;

    [Test]
    procedure MediaFieldAndSubscriber_Used_NamesTheSubscriber()
    var
        Row: Record "LT TRF MediaSub";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        AssertRefused(Ok, SubscribedErr, Row.Count());
    end;

    [Test]
    procedure MediaFieldAndFlowFilter_Used_NamesTheMediaField()
    var
        Row: Record "LT TRF MediaFlow";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.SetRange(Total, 5);
        ClearLastError();
        Ok := Row.Truncate();
        Row.Reset();
        AssertRefused(Ok, MediaErr, Row.Count());
    end;

    [Test]
    procedure MediaFieldAndFlowFilter_Statement_NamesTheMediaField()
    var
        Row: Record "LT TRF MediaFlow";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        Row.SetRange(Total, 5);
        asserterror Row.Truncate();
        Assert.AreEqual(MediaErr, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
        Row.Reset();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;
}

codeunit 72198 "LT TRF FlowFilter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        FlowFilterErr: Label 'Truncate does not support filters on FlowFields.', Locked = true;

    local procedure AssertRefusal()
    begin
        Assert.AreEqual(FlowFilterErr, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
    end;

    local procedure Seed(var Row: Record "LT TRF Flow")
    begin
        Row.Reset();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
    end;

    [Test]
    procedure FlowFilter_Used()
    var
        Row: Record "LT TRF Flow";
        Ok: Boolean;
    begin
        Seed(Row);
        Row.SetRange(Total, 5);
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefusal();
        Row.Reset();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure FlowFilter_Statement_ErrorCode()
    var
        Row: Record "LT TRF Flow";
    begin
        Seed(Row);
        Commit();
        Row.SetRange(Total, 5);
        asserterror Row.Truncate();
        AssertRefusal();
        Row.Reset();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure FlowFilterInGroup2_Used()
    var
        Row: Record "LT TRF Flow";
        Ok: Boolean;
    begin
        Seed(Row);
        Row.FilterGroup(2);
        Row.SetRange(Total, 5);
        Row.FilterGroup(0);
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefusal();
        Row.Reset();
        Row.FilterGroup(2);
        Row.SetRange(Total);
        Row.FilterGroup(0);
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure FlowFilterInGroup2_Statement()
    var
        Row: Record "LT TRF Flow";
    begin
        Seed(Row);
        Commit();
        Row.FilterGroup(2);
        Row.SetRange(Total, 5);
        Row.FilterGroup(0);
        asserterror Row.Truncate();
        AssertRefusal();
        Row.FilterGroup(2);
        Row.SetRange(Total);
        Row.FilterGroup(0);
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure FlowFilterAndSubscriber_Used_NamesTheSubscriber()
    var
        Row: Record "LT TRF FlowSub";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.SetRange(Total, 5);
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        Assert.AreEqual('Truncate is not supported when the OnBeforeDelete and/or OnAfterDelete event is subscribed. Please remove the events subscriptions or use DeleteAll.', GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
        Row.Reset();
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure FlowFieldTable_WithoutAFilter_Used()
    var
        Row: Record "LT TRF Flow";
        Ok: Boolean;
    begin
        Seed(Row);
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsTrue(Ok, 'result');
        Assert.AreEqual(0, Row.Count(), 'rows left');
    end;
}

codeunit 72199 "LT TRF Try Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        TryErr: Label 'Truncate is not supported in try functions.', Locked = true;
        TemporaryErr: Label 'Temporary tables does not support truncation.', Locked = true;

    local procedure AssertRefusal(ExpectedText: Text)
    begin
        Assert.AreEqual(ExpectedText, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
    end;

    [Test]
    procedure UsedInUsedTry_SubscribedTable()
    var
        Row: Record "LT TRF After";
        Ok, Returned : Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedAfter(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TryErr);
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure StatementInUsedTry_SubscribedTable()
    var
        Row: Record "LT TRF After";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Assert.IsFalse(TryStatementAfter(), 'TryFunction result');
        AssertRefusal(TryErr);
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure UsedInUsedTry_PlainTable()
    var
        Row: Record "LT TRF Plain";
        Ok, Returned : Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedPlain(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TryErr);
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure UsedInUsedTry_MediaTable()
    var
        Row: Record "LT TRF Media";
        Ok, Returned : Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedMedia(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TryErr);
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure UsedInUsedTry_TemporaryRecord()
    var
        Ok, Returned : Boolean;
    begin
        ClearLastError();
        Ok := true;
        Returned := TryUsedTemporary(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TemporaryErr);
    end;

    [Test]
    procedure UsedInUsedTry_RecordRef()
    var
        Row: Record "LT TRF Plain";
        Ok, Returned : Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedRecordRef(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TryErr);
        Assert.AreEqual(1, Row.Count(), 'rows left');
    end;

    [Test]
    procedure CodeunitRunAfterARefusedUsedTruncate()
    // The refused Truncate() leaves no write transaction open: a used Codeunit.Run is allowed.
    var
        Row: Record "LT TRF After";
        Ok, Ran : Boolean;
    begin
        Commit();
        ClearLastError();
        Ok := Row.Truncate();
        Ran := Codeunit.Run(Codeunit::"LT TRF Noop");
        Assert.IsFalse(Ok, 'result');
        Assert.IsTrue(Ran, 'Codeunit.Run result');
    end;

    [TryFunction]
    local procedure TryUsedAfter(var Ok: Boolean)
    var
        Row: Record "LT TRF After";
    begin
        Ok := Row.Truncate();
    end;

    [TryFunction]
    local procedure TryStatementAfter()
    var
        Row: Record "LT TRF After";
    begin
        Row.Truncate();
    end;

    [TryFunction]
    local procedure TryUsedPlain(var Ok: Boolean)
    var
        Row: Record "LT TRF Plain";
    begin
        Ok := Row.Truncate();
    end;

    [TryFunction]
    local procedure TryUsedMedia(var Ok: Boolean)
    var
        Row: Record "LT TRF Media";
    begin
        Ok := Row.Truncate();
    end;

    [TryFunction]
    local procedure TryUsedTemporary(var Ok: Boolean)
    var
        TempRow: Record "LT TRF Plain" temporary;
    begin
        Ok := TempRow.Truncate();
    end;

    [TryFunction]
    local procedure TryUsedRecordRef(var Ok: Boolean)
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT TRF Plain");
        Ok := Ref.Truncate();
    end;
}

codeunit 72200 "LT TRF Temporary Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        TemporaryErr: Label 'Temporary tables does not support truncation.', Locked = true;

    [Test]
    procedure TemporaryOfSubscribedTable_Used_NamesTheTemporaryRecord()
    var
        TempRow: Record "LT TRF After" temporary;
        Ok: Boolean;
    begin
        TempRow.Id := 1;
        TempRow.Insert();
        ClearLastError();
        Ok := TempRow.Truncate();
        Assert.IsFalse(Ok, 'result');
        Assert.AreEqual(TemporaryErr, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
        Assert.AreEqual(1, TempRow.Count(), 'rows left');
    end;

    [Test]
    procedure TemporaryOfSubscribedTable_Statement_NamesTheTemporaryRecord()
    var
        TempRow: Record "LT TRF After" temporary;
    begin
        TempRow.Id := 1;
        TempRow.Insert();
        asserterror TempRow.Truncate();
        Assert.AreEqual(TemporaryErr, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
        Assert.AreEqual(1, TempRow.Count(), 'rows left');
    end;
}

codeunit 72201 "LT TRF Pair Tests"
{
    // Which text a refused Truncate() names when more than one reason holds (measured on BC 28.5):
    // a used TryFunction, then a delete subscriber, then a Media or MediaSet field, then a FlowField filter.

    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SubscribedErr: Label 'Truncate is not supported when the OnBeforeDelete and/or OnAfterDelete event is subscribed. Please remove the events subscriptions or use DeleteAll.', Locked = true;
        MediaErr: Label 'Truncate is not supported when the field has Media and/or MediaSet fields.', Locked = true;
        FlowFilterErr: Label 'Truncate does not support filters on FlowFields.', Locked = true;
        TryErr: Label 'Truncate is not supported in try functions.', Locked = true;

    local procedure AssertRefusal(ExpectedText: Text; Rows: Integer)
    begin
        Assert.AreEqual(ExpectedText, GetLastErrorText(), 'error text');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'error code');
        Assert.AreEqual(1, Rows, 'rows left');
    end;

    [Test]
    procedure MediaAndStaticSubscriber_Used()
    var
        Row: Record "LT TRF MediaStatic";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure MediaAndStaticSubscriber_Statement()
    var
        Row: Record "LT TRF MediaStatic";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        asserterror Row.Truncate();
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure MediaSetAndStaticSubscriber_Used()
    var
        Row: Record "LT TRF SetStatic";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        ClearLastError();
        Ok := Row.Truncate();
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure MediaSetAndStaticSubscriber_Statement()
    var
        Row: Record "LT TRF SetStatic";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        asserterror Row.Truncate();
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure MediaAndManualSubscriber_Statement()
    var
        Row: Record "LT TRF MediaSub";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        asserterror Row.Truncate();
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure FlowFilterAndStaticSubscriber_Statement()
    var
        Row: Record "LT TRF FlowSub";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        Row.SetRange(Total, 0);
        asserterror Row.Truncate();
        Row.Reset();
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure FlowFilterAndManualSubscriber_Used()
    var
        Row: Record "LT TRF FlowManual";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.SetRange(Total, 0);
        ClearLastError();
        Ok := Row.Truncate();
        Row.Reset();
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure FlowFilterAndManualSubscriber_Statement()
    var
        Row: Record "LT TRF FlowManual";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        Row.SetRange(Total, 0);
        asserterror Row.Truncate();
        Row.Reset();
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure MediaFlowFilterAndStaticSubscriber_Used()
    var
        Row: Record "LT TRF MFStatic";
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.SetRange(Total, 0);
        ClearLastError();
        Ok := Row.Truncate();
        Row.Reset();
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure MediaFlowFilterAndStaticSubscriber_Statement()
    var
        Row: Record "LT TRF MFStatic";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        Row.SetRange(Total, 0);
        asserterror Row.Truncate();
        Row.Reset();
        AssertRefusal(SubscribedErr, Row.Count());
    end;

    [Test]
    procedure StatementInUsedTry_MediaTable()
    var
        Row: Record "LT TRF Media";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Assert.IsFalse(TryStatementMedia(), 'TryFunction result');
        AssertRefusal(TryErr, Row.Count());
    end;

    [Test]
    procedure UsedInUsedTry_FlowFilter()
    var
        Row: Record "LT TRF Flow";
        Ok, Returned : Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedFlow(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TryErr, Row.Count());
    end;

    [Test]
    procedure StatementInUsedTry_FlowFilter()
    var
        Row: Record "LT TRF Flow";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Assert.IsFalse(TryStatementFlow(), 'TryFunction result');
        AssertRefusal(TryErr, Row.Count());
    end;

    [Test]
    procedure UsedInUsedTry_StaticSubscriber()
    var
        Row: Record "LT TRF Static";
        Ok, Returned : Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedStatic(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TryErr, Row.Count());
    end;

    [Test]
    procedure StatementInUsedTry_StaticSubscriber()
    var
        Row: Record "LT TRF Static";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Assert.IsFalse(TryStatementStatic(), 'TryFunction result');
        AssertRefusal(TryErr, Row.Count());
    end;

    [Test]
    procedure UsedInUsedTry_MediaAndStaticSubscriber()
    var
        Row: Record "LT TRF MediaStatic";
        Ok, Returned : Boolean;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedMediaStatic(Ok);
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        AssertRefusal(TryErr, Row.Count());
    end;

    [Test]
    procedure StatementInUsedTry_MediaAndStaticSubscriber()
    var
        Row: Record "LT TRF MediaStatic";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        ClearLastError();
        Assert.IsFalse(TryStatementMediaStatic(), 'TryFunction result');
        AssertRefusal(TryErr, Row.Count());
    end;

    [Test]
    procedure CodeunitRunAfterARefusedUsedTruncate_MediaTable()
    var
        Row: Record "LT TRF Media";
        Ok, Ran : Boolean;
    begin
        Commit();
        ClearLastError();
        Ok := Row.Truncate();
        Ran := Codeunit.Run(Codeunit::"LT TRF Noop");
        Assert.IsFalse(Ok, 'result');
        Assert.IsTrue(Ran, 'Codeunit.Run result');
    end;

    [Test]
    procedure CodeunitRunAfterARefusedUsedTruncate_FlowFilter()
    var
        Row: Record "LT TRF Flow";
        Ok, Ran : Boolean;
    begin
        Commit();
        Row.SetRange(Total, 0);
        ClearLastError();
        Ok := Row.Truncate();
        Ran := Codeunit.Run(Codeunit::"LT TRF Noop");
        Assert.IsFalse(Ok, 'result');
        Assert.IsTrue(Ran, 'Codeunit.Run result');
    end;

    [Test]
    procedure CodeunitRunAfterARefusedUsedTruncate_InUsedTry()
    var
        Ok, Returned, Ran : Boolean;
    begin
        Commit();
        ClearLastError();
        Ok := true;
        Returned := TryUsedStatic(Ok);
        Ran := Codeunit.Run(Codeunit::"LT TRF Noop");
        Assert.IsTrue(Returned, 'TryFunction result');
        Assert.IsFalse(Ok, 'result');
        Assert.IsTrue(Ran, 'Codeunit.Run result');
    end;

    [TryFunction]
    local procedure TryStatementMedia()
    var
        Row: Record "LT TRF Media";
    begin
        Row.Truncate();
    end;

    [TryFunction]
    local procedure TryUsedFlow(var Ok: Boolean)
    var
        Row: Record "LT TRF Flow";
    begin
        Row.SetRange(Total, 0);
        Ok := Row.Truncate();
    end;

    [TryFunction]
    local procedure TryStatementFlow()
    var
        Row: Record "LT TRF Flow";
    begin
        Row.SetRange(Total, 0);
        Row.Truncate();
    end;

    [TryFunction]
    local procedure TryUsedStatic(var Ok: Boolean)
    var
        Row: Record "LT TRF Static";
    begin
        Ok := Row.Truncate();
    end;

    [TryFunction]
    local procedure TryStatementStatic()
    var
        Row: Record "LT TRF Static";
    begin
        Row.Truncate();
    end;

    [TryFunction]
    local procedure TryUsedMediaStatic(var Ok: Boolean)
    var
        Row: Record "LT TRF MediaStatic";
    begin
        Ok := Row.Truncate();
    end;

    [TryFunction]
    local procedure TryStatementMediaStatic()
    var
        Row: Record "LT TRF MediaStatic";
    begin
        Row.Truncate();
    end;
}
