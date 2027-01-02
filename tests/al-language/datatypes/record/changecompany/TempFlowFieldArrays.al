// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Assert; TFC Row and TFC Line; TFT Lib (codeunit 83171, data and second company).
// Which company the elements of an array of temporary records read for their FlowFields.
// In the expected texts S is the session company and O the other company: "CurrentCompany value".
// TFC Line for row 1: 102 in S and 102000 in O. An element that did not call ChangeCompany can read another element's company.

// local object: a codeunit that holds an array of temporary records and clears it.
codeunit 83167 "TFT Array Owner"
{
    var
        Held: array[3] of Record "TFC Row" temporary;

    procedure Change(Index: Integer; Name: Text)
    begin
        Held[Index].ChangeCompany(Name);
    end;

    procedure ShareOut(Index: Integer; var Target: Record "TFC Row" temporary)
    begin
        Target.Copy(Held[Index], true);
    end;

    procedure DoClearAll()
    begin
        ClearAll();
    end;

    procedure Read(Index: Integer): Text
    var
        Lib: Codeunit "TFT Lib";
    begin
        exit(Lib.St(Held[Index]));
    end;
}

codeunit 83170 "TFT Array Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Lib: Codeunit "TFT Lib";

    local procedure ByValue(Row: Record "TFC Row" temporary): Text
    begin
        exit(Lib.St(Row));
    end;

    local procedure ArrayByValue(Rows: array[3] of Record "TFC Row" temporary): Text
    begin
        exit(Lib.St(Rows[1]) + ',' + Lib.St(Rows[2]) + ',' + Lib.St(Rows[3]));
    end;

    local procedure ArrayByVar(var Rows: array[3] of Record "TFC Row" temporary): Text
    begin
        Rows[3].ChangeCompany(Lib.Other());
        exit(Lib.St(Rows[1]) + ',' + Lib.St(Rows[2]) + ',' + Lib.St(Rows[3]));
    end;

    local procedure ChangeElement(var Row: Record "TFC Row" temporary; Name: Text)
    begin
        Row.ChangeCompany(Name);
    end;

    [Test]
    procedure ElementsUsedBeforeAndAfterAnotherChanges()
    // CLAIM: an element used before another element changes company keeps the session company.
    var
        Rows: array[3] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Assert.AreEqual('S 102', Lib.St(Rows[2]), '2 before');
        Rows[1].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102', Lib.St(Rows[2]), '2');
        Assert.AreEqual('O 102000', Lib.St(Rows[1]), '1');
        Assert.AreEqual('S 102', Lib.St(Rows[3]), '3 first use');
        Lib.Done();
    end;

    [Test]
    procedure TheSecondElementChanges_OthersReadItsCompany()
    // CLAIM: elements not used before read the company that the second element changed to.
    var
        Rows: array[3] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[2].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102000', Lib.St(Rows[1]), '1');
        Assert.AreEqual('O 102000', Lib.St(Rows[2]), '2');
        Assert.AreEqual('S 102000', Lib.St(Rows[3]), '3');
        Lib.Done();
    end;

    [Test]
    procedure ChangeBack_AfterAnElementTookTheCompany()
    // CLAIM: an element keeps the company it took at its first use when the other element changes back.
    var
        Rows: array[3] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[1].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102000', Lib.St(Rows[2]), '2 in O');
        Rows[1].ChangeCompany();
        Assert.AreEqual('S 102000', Lib.St(Rows[2]), '2');
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1');
        Rows[1].ChangeCompany(Lib.Other());
        Rows[2].ChangeCompany(CompanyName());
        Assert.AreEqual('O 102000', Lib.St(Rows[1]), '1 after 2 back');
        Assert.AreEqual('S 102', Lib.St(Rows[2]), '2 after 2 back');
        Lib.Done();
    end;

    [Test]
    procedure ShareOfAnElement_TakenBeforeAnotherChanges()
    // CLAIM: a ShareTable copy of an element taken before another element changes company reads the session company.
    var
        Rows: array[3] of Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
        C: Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        B.Copy(Rows[1], true);
        Rows[2].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102', Lib.St(B), 'B');
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1');
        C.Copy(Rows[1], true);
        Assert.AreEqual('S 102', Lib.St(C), 'C');
        Rows[2].ChangeCompany();
        Assert.AreEqual('S 102', Lib.St(C), 'C after back');
        C.ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1 after C in O');
        Lib.Done();
    end;

    [Test]
    procedure ShareOfAChangedElement_CarriesTheCompany()
    // CLAIM: an element that changed company passes it to a ShareTable copy; the other element read it at first use; Clear of the array goes back.
    var
        Rows: array[2] of Record "TFC Row" temporary;
        A: Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[1].ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102000', Lib.St(Rows[1]), 'element 1');
        Assert.AreEqual('S 102000', Lib.St(Rows[2]), 'element 2');
        A.Copy(Rows[1], true);
        Assert.AreEqual('S 102000', Lib.St(A), 'copy of element 1');
        Clear(Rows);
        Assert.AreEqual('S 102', Lib.St(Rows[1]), 'element 1 after Clear');
        Lib.Done();
    end;

    [Test]
    procedure AnElementTakesAShare()
    // CLAIM: an element that takes a ShareTable copy reads that company; which company the other elements then read.
    var
        Rows: array[3] of Record "TFC Row" temporary;
        A: Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        A.ChangeCompany(Lib.Other());
        Rows[1].Copy(A, true);
        Assert.AreEqual('S 102000', Lib.St(Rows[1]), '1');
        Assert.AreEqual('S 102000', Lib.St(Rows[2]), '2');
        Rows[1].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102000', Lib.St(Rows[2]), '2 after 1 in O');
        Rows[2].ChangeCompany(Lib.Other());
        Rows[1].ChangeCompany();
        Assert.AreEqual('O 102000', Lib.St(Rows[2]), '2 in O, 1 back');
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1 back');
        Rows[3].ChangeCompany();
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1 after 3 back');
        Assert.AreEqual('O 102000', Lib.St(Rows[2]), '2 after 3 back');
        Lib.Done();
    end;

    [Test]
    procedure ClearOfOneElement_GoesBack()
    // CLAIM: Clear of a changed element goes back to the session company, and the other elements read the session company.
    var
        Rows: array[3] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[1].ChangeCompany(Lib.Other());
        Clear(Rows[1]);
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1');
        Assert.AreEqual('S 102', Lib.St(Rows[2]), '2');
        Clear(Rows[2]);
        Assert.AreEqual('S 102', Lib.St(Rows[2]), '2 cleared');
        Assert.AreEqual('S 102', Lib.St(Rows[3]), '3');
        Lib.Done();
    end;

    [Test]
    procedure ClearOfTheArray_GoesBack()
    // CLAIM: Clear of the array goes back to the session company; an element used after the Clear keeps it.
    var
        Rows: array[3] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[2].ChangeCompany(Lib.Other());
        Clear(Rows);
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1');
        Assert.AreEqual('S 102', Lib.St(Rows[2]), '2');
        Rows[2].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1 again');
        Lib.Done();
    end;

    [Test]
    procedure ClearOneElementThenAnotherChanges()
    // CLAIM: Clear of an unused element does not stop it from reading another element's company at its first use.
    var
        Rows: array[3] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Clear(Rows[1]);
        Rows[2].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102000', Lib.St(Rows[1]), '1');
        Assert.AreEqual('S 102000', Lib.St(Rows[3]), '3');
        Rows[1].ChangeCompany(Lib.Other());
        Rows[2].ChangeCompany();
        Assert.AreEqual('O 102000', Lib.St(Rows[1]), '1 in O, 2 back');
        Assert.AreEqual('S 102000', Lib.St(Rows[3]), '3 then');
        Lib.Done();
    end;

    [Test]
    procedure AssignAndCopyOfElements()
    // CLAIM: := and Copy into another element, used then for the first time, read the changed company; := into a plain record reads the session company.
    var
        Rows: array[3] of Record "TFC Row" temporary;
        A: Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[1].ChangeCompany(Lib.Other());
        Rows[2] := Rows[1];
        Assert.AreEqual('S 102000', Lib.St(Rows[2]), '2');
        A := Rows[1];
        Assert.AreEqual('S 102', Lib.St(A), 'A');
        Rows[3].Copy(Rows[1]);
        Assert.AreEqual('S 102000', Lib.St(Rows[3]), '3');
        Rows[1] := A;
        Assert.AreEqual('O 102000', Lib.St(Rows[1]), '1');
        Lib.Done();
    end;

    [Test]
    procedure ElementsAsParameters()
    // CLAIM: an element by value reads the session company; an array by var reads through to its elements.
    var
        Rows: array[3] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[1].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102', ByValue(Rows[1]), '1 by value');
        Assert.AreEqual('S 102', ByValue(Rows[2]), '2 by value');
        Assert.AreEqual('S 102,S 102,S 102', ArrayByValue(Rows), 'array by value');
        Rows[1].ChangeCompany();
        Assert.AreEqual('S 102,S 102000,O 102000', ArrayByVar(Rows), 'array by var');
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1');
        Rows[3].ChangeCompany();
        ChangeElement(Rows[2], Lib.Other());
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1 after element by var');
        Lib.Done();
    end;

    [Test]
    procedure TwoDimensions()
    // CLAIM: in a two-dimensional array the unused elements read the changed element's company.
    var
        Rows: array[2, 2] of Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Rows[1, 2].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102000', Lib.St(Rows[1, 1]), '1,1');
        Assert.AreEqual('O 102000', Lib.St(Rows[1, 2]), '1,2');
        Assert.AreEqual('S 102000', Lib.St(Rows[2, 1]), '2,1');
        Assert.AreEqual('S 102000', Lib.St(Rows[2, 2]), '2,2');
        Lib.Done();
    end;

    [Test]
    procedure RefsAndVariantsOfElements()
    // CLAIM: GetTable of an element that did not change company reads the session company, also after another element changes.
    var
        Rows: array[3] of Record "TFC Row" temporary;
        RecRef: RecordRef;
        V: Variant;
    begin
        Lib.Initialize();
        RecRef.GetTable(Rows[1]);
        Rows[2].ChangeCompany(Lib.Other());
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'ref of 1');
        Clear(RecRef);
        RecRef.GetTable(Rows[1]);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'ref of 1 after');
        RecRef.ChangeCompany();
        Assert.AreEqual('S 102', Lib.St(Rows[1]), '1 after ref back');
        V := Rows[1];
        Clear(RecRef);
        RecRef.GetTable(V);
        Assert.AreEqual('S 102', Lib.StRef(RecRef), 'ref of variant');
        Lib.Done();
    end;

    [Test]
    procedure GlobalArray_ClearAllOfTheCallerLeavesIt()
    // CLAIM: ClearAll of the calling codeunit does not clear the array of another codeunit: its element 1 reads the company element 2 changed to.
    var
        Owner: Codeunit "TFT Array Owner";
        B: Record "TFC Row" temporary;
    begin
        Lib.Initialize();
        Owner.Change(2, Lib.Other());
        Owner.Read(1);
        Owner.ShareOut(3, B);
        Lib.St(B);
        ClearAll();
        Assert.AreEqual('S 102000', Owner.Read(1), '1 after ClearAll');
        Lib.Done();
    end;

    [Test]
    procedure ClearAll_OfAGlobalArray_GoesBack()
    // CLAIM: ClearAll in the codeunit that holds the array goes back to the session company for every element.
    var
        Owner: Codeunit "TFT Array Owner";
    begin
        Lib.Initialize();
        Owner.Change(2, Lib.Other());
        Assert.AreEqual('S 102000', Owner.Read(1), '1');
        Assert.AreEqual('O 102000', Owner.Read(2), '2');
        Owner.DoClearAll();
        Assert.AreEqual('S 102', Owner.Read(1), '1 after');
        Assert.AreEqual('S 102', Owner.Read(2), '2 after');
        Lib.Done();
    end;

    [Test]
    procedure TempArrayRows_AndStoredArray()
    // CLAIM: the elements of a temporary array share rows; a filter on a FlowField of an unused element reads the changed company; stored elements do not.
    var
        Rows: array[2] of Record "TFC Row" temporary;
        Stored: array[2] of Record "TFC Row";
    begin
        Lib.Initialize();
        Rows[1].ChangeCompany(Lib.Other());
        Rows[1].Id := 1;
        Rows[1].Insert();
        Assert.AreEqual(1, Rows[2].Count(), 'count of 2');
        Rows[2].SetRange(SumF, 102000);
        Assert.AreEqual(1, Rows[2].Count(), 'filter in 2');
        Stored[1].ChangeCompany(Lib.Other());
        Assert.AreEqual('O 102000', Lib.St(Stored[1]), 'stored 1');
        Assert.AreEqual('S 102', Lib.St(Stored[2]), 'stored 2');
        Lib.Done();
    end;
}
