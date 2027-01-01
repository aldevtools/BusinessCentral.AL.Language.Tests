// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
// Scope: in-scope. A codeunit searched in a List, under a used [TryFunction] (in an argument and in the receiver), as a
//   statement, alone, and in the body of a [TryFunction] whose result is used or dropped.
// Fixtures used: Library Assert; "TAE Side", "TAE Worker" (TryArgReceiverFixtures.al).
// Probe: written for al-runner issue 12871, observed on BC 28.5. Every literal asserted below is what BC produced.
// Facts: an outcome is `<result>|<body ran>|<seen>|<last error text>|<code>` when the call returned, and
//   `raised|<seen>|<last error text>|<code>` when the error left the statement; `<seen>` ends in the number of elements.
// Results: a List of codeunits supports none of Contains, IndexOf, LastIndexOf and Remove, empty or filled; the used
//   [TryFunction] call traps that error. A List of interfaces searched with a codeunit variable names its own handle type.
//   A dropped result of Contains, IndexOf or LastIndexOf does not compile (AL0192), so only Remove has statement cases.
// BC versions: 27, 28, 29

codeunit 77328 "TAE Codeunit Search Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Ran: Boolean;
        Ended: Boolean;
        Seen: Text;
        Outcome: Text;

    [Test] procedure Contains_Empty_Argument() begin Codeunits('Contains', 'Empty', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Empty_Receiver() begin Codeunits('Contains', 'Empty', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Empty_Alone() begin Codeunits('Contains', 'Empty', 'Alone', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure Contains_Same_Argument() begin Codeunits('Contains', 'Same', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Same_Receiver() begin Codeunits('Contains', 'Same', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Same_Alone() begin Codeunits('Contains', 'Same', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Contains_Other_Argument() begin Codeunits('Contains', 'Other', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Other_Alone() begin Codeunits('Contains', 'Other', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Empty_Argument() begin Codeunits('IndexOf', 'Empty', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Empty_Receiver() begin Codeunits('IndexOf', 'Empty', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Empty_Alone() begin Codeunits('IndexOf', 'Empty', 'Alone', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Same_Argument() begin Codeunits('IndexOf', 'Same', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Same_Receiver() begin Codeunits('IndexOf', 'Same', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Same_Alone() begin Codeunits('IndexOf', 'Same', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Other_Argument() begin Codeunits('IndexOf', 'Other', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Other_Alone() begin Codeunits('IndexOf', 'Other', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Empty_Argument() begin Codeunits('LastIndexOf', 'Empty', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Empty_Receiver() begin Codeunits('LastIndexOf', 'Empty', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Empty_Alone() begin Codeunits('LastIndexOf', 'Empty', 'Alone', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Same_Argument() begin Codeunits('LastIndexOf', 'Same', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Same_Receiver() begin Codeunits('LastIndexOf', 'Same', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Same_Alone() begin Codeunits('LastIndexOf', 'Same', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Other_Argument() begin Codeunits('LastIndexOf', 'Other', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_Argument() begin Codeunits('Remove', 'Empty', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_Receiver() begin Codeunits('Remove', 'Empty', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_Alone() begin Codeunits('Remove', 'Empty', 'Alone', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_Statement() begin Codeunits('Remove', 'Empty', 'Statement', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_Argument() begin Codeunits('Remove', 'Same', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_Receiver() begin Codeunits('Remove', 'Same', 'Receiver', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_Alone() begin Codeunits('Remove', 'Same', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_Statement() begin Codeunits('Remove', 'Same', 'Statement', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Other_Argument() begin Codeunits('Remove', 'Other', 'Argument', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Interfaces_Contains_Argument() begin Interfaces('Contains', 'Argument', Trapped('NavInterfaceHandle')); end;
    [Test] procedure Interfaces_Contains_Alone() begin Interfaces('Contains', 'Alone', Raised('', 'NavInterfaceHandle')); end;
    [Test] procedure Interfaces_IndexOf_Argument() begin Interfaces('IndexOf', 'Argument', Trapped('NavInterfaceHandle')); end;
    [Test] procedure Interfaces_IndexOf_Alone() begin Interfaces('IndexOf', 'Alone', Raised('', 'NavInterfaceHandle')); end;

    [Test] procedure LastIndexOf_Other_Alone() begin Codeunits('LastIndexOf', 'Other', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Other_Alone() begin Codeunits('Remove', 'Other', 'Alone', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Other_Statement() begin Codeunits('Remove', 'Other', 'Statement', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Contains_Empty_Body() begin Codeunits('Contains', 'Empty', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Empty_BodyDropped() begin Codeunits('Contains', 'Empty', 'BodyDropped', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure Contains_Same_Body() begin Codeunits('Contains', 'Same', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Same_BodyDropped() begin Codeunits('Contains', 'Same', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Contains_Other_Body() begin Codeunits('Contains', 'Other', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Contains_Other_BodyDropped() begin Codeunits('Contains', 'Other', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Empty_Body() begin Codeunits('IndexOf', 'Empty', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Empty_BodyDropped() begin Codeunits('IndexOf', 'Empty', 'BodyDropped', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Same_Body() begin Codeunits('IndexOf', 'Same', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Same_BodyDropped() begin Codeunits('IndexOf', 'Same', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Other_Body() begin Codeunits('IndexOf', 'Other', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure IndexOf_Other_BodyDropped() begin Codeunits('IndexOf', 'Other', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Empty_Body() begin Codeunits('LastIndexOf', 'Empty', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Empty_BodyDropped() begin Codeunits('LastIndexOf', 'Empty', 'BodyDropped', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Same_Body() begin Codeunits('LastIndexOf', 'Same', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Same_BodyDropped() begin Codeunits('LastIndexOf', 'Same', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Other_Body() begin Codeunits('LastIndexOf', 'Other', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure LastIndexOf_Other_BodyDropped() begin Codeunits('LastIndexOf', 'Other', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_Body() begin Codeunits('Remove', 'Empty', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_BodyDropped() begin Codeunits('Remove', 'Empty', 'BodyDropped', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_BodyStatement() begin Codeunits('Remove', 'Empty', 'BodyStatement', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Empty_BodyStatementDropped() begin Codeunits('Remove', 'Empty', 'BodyStatementDropped', Raised(';0', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_Body() begin Codeunits('Remove', 'Same', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_BodyDropped() begin Codeunits('Remove', 'Same', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_BodyStatement() begin Codeunits('Remove', 'Same', 'BodyStatement', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Same_BodyStatementDropped() begin Codeunits('Remove', 'Same', 'BodyStatementDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Other_Body() begin Codeunits('Remove', 'Other', 'Body', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Other_BodyDropped() begin Codeunits('Remove', 'Other', 'BodyDropped', Raised(';1', 'NavCodeunitHandle')); end;
    [Test] procedure Remove_Other_BodyStatement() begin Codeunits('Remove', 'Other', 'BodyStatement', Trapped('NavCodeunitHandle')); end;
    [Test] procedure Remove_Other_BodyStatementDropped() begin Codeunits('Remove', 'Other', 'BodyStatementDropped', Raised(';1', 'NavCodeunitHandle')); end;

    local procedure NotSupported(Handle: Text): Text
    begin
        exit(StrSubstNo('The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.%1''.|NotSupportedOperation', Handle));
    end;

    local procedure Trapped(Handle: Text): Text
    begin
        exit('No|No||' + NotSupported(Handle));
    end;

    local procedure Raised(SeenBefore: Text; Handle: Text): Text
    begin
        exit('raised|' + SeenBefore + '|' + NotSupported(Handle));
    end;

    local procedure Codeunits(Method: Text; State: Text; Form: Text; Expected: Text)
    var
        Items: List of [Codeunit "TAE Worker"];
        Item: Codeunit "TAE Worker";
        OtherItem: Codeunit "TAE Worker";
    begin
        Start();
        case State of
            'Same':
                Items.Add(Item);
            'Other':
                Items.Add(OtherItem);
        end;
        case Method + '|' + Form of
            'Contains|Body', 'IndexOf|Body', 'LastIndexOf|Body', 'Remove|Body':
                asserterror Finish(TrySearch(Items, Item, Method, false));
            'Contains|BodyDropped', 'IndexOf|BodyDropped', 'LastIndexOf|BodyDropped', 'Remove|BodyDropped':
                asserterror
                begin
                    TrySearch(Items, Item, Method, false);
                    Finish(true);
                end;
            'Remove|BodyStatement':
                asserterror Finish(TrySearch(Items, Item, Method, true));
            'Remove|BodyStatementDropped':
                asserterror
                begin
                    TrySearch(Items, Item, Method, true);
                    Finish(true);
                end;
            'Contains|Argument':
                asserterror Finish(TryValue(Items.Contains(Item)));
            'Contains|Receiver':
                asserterror Finish(Pick(Items.Contains(Item)).TryDo(Ran));
            'Contains|Alone':
                asserterror
                begin
                    Seen := Format(Items.Contains(Item));
                    Finish(true);
                end;
            'IndexOf|Argument':
                asserterror Finish(TryValue(Items.IndexOf(Item)));
            'IndexOf|Receiver':
                asserterror Finish(Pick(Items.IndexOf(Item)).TryDo(Ran));
            'IndexOf|Alone':
                asserterror
                begin
                    Seen := Format(Items.IndexOf(Item));
                    Finish(true);
                end;
            'LastIndexOf|Argument':
                asserterror Finish(TryValue(Items.LastIndexOf(Item)));
            'LastIndexOf|Receiver':
                asserterror Finish(Pick(Items.LastIndexOf(Item)).TryDo(Ran));
            'LastIndexOf|Alone':
                asserterror
                begin
                    Seen := Format(Items.LastIndexOf(Item));
                    Finish(true);
                end;
            'Remove|Argument':
                asserterror Finish(TryValue(Items.Remove(Item)));
            'Remove|Receiver':
                asserterror Finish(Pick(Items.Remove(Item)).TryDo(Ran));
            'Remove|Statement':
                asserterror
                begin
                    Items.Remove(Item);
                    Finish(true);
                end;
            'Remove|Alone':
                asserterror
                begin
                    Seen := Format(Items.Remove(Item));
                    Finish(true);
                end;
        end;
        Seen := Seen + ';' + Format(Items.Count());
        Check(Expected);
    end;

    local procedure Interfaces(Method: Text; Form: Text; Expected: Text)
    var
        Sides: List of [Interface "TAE Side"];
        Item: Codeunit "TAE Worker";
        Side: Interface "TAE Side";
    begin
        Start();
        Side := Item;
        Sides.Add(Side);
        case Method + '|' + Form of
            'Contains|Argument':
                asserterror Finish(TryValue(Sides.Contains(Item)));
            'Contains|Alone':
                asserterror
                begin
                    Seen := Format(Sides.Contains(Item));
                    Finish(true);
                end;
            'IndexOf|Argument':
                asserterror Finish(TryValue(Sides.IndexOf(Item)));
            'IndexOf|Alone':
                asserterror
                begin
                    Seen := Format(Sides.IndexOf(Item));
                    Finish(true);
                end;
        end;
        Check(Expected);
    end;

    [TryFunction]
    local procedure TrySearch(var Items: List of [Codeunit "TAE Worker"]; var Item: Codeunit "TAE Worker"; Method: Text; Statement: Boolean)
    begin
        case Method of
            'Contains':
                Seen := Format(Items.Contains(Item));
            'IndexOf':
                Seen := Format(Items.IndexOf(Item));
            'LastIndexOf':
                Seen := Format(Items.LastIndexOf(Item));
            'Remove':
                if Statement then
                    Items.Remove(Item)
                else
                    Seen := Format(Items.Remove(Item));
        end;
        Ran := true;
    end;

    [TryFunction]
    local procedure TryValue(Value: Variant)
    begin
        Ran := true;
        Seen := Format(Value);
    end;

    local procedure Pick(Value: Variant): Codeunit "TAE Worker"
    var
        Item: Codeunit "TAE Worker";
    begin
        Seen := Format(Value);
        exit(Item);
    end;

    local procedure Start()
    begin
        Ran := false;
        Ended := false;
        Seen := '';
        Outcome := '';
        ClearLastError();
    end;

    local procedure Finish(Result: Boolean)
    begin
        Ended := true;
        Outcome := Format(Result) + '|' + Format(Ran) + '|' + Seen + '|' + GetLastErrorText() + '|' + GetLastErrorCode();
        Error('stop');
    end;

    local procedure Check(Expected: Text)
    begin
        if not Ended then
            Outcome := 'raised|' + Seen + '|' + GetLastErrorText() + '|' + GetLastErrorCode();
        Assert.AreEqual(Expected, Outcome, 'outcome');
    end;
}
